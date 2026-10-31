import mqtt, { type MqttClient } from 'mqtt';
import type { DeviceKey, HomeState, PresetScenario } from '../types/home.types';
import { MAQUETTE_SOURCE, ROOM_KEY } from '../store/constants';

/**
 * Passerelle MQTT du jumeau numérique.
 *
 * Contrat (identique au backend Spring Boot) :
 *  - Backend -> Maquette : {prefix}/home/{zone}/{device}/set     (ordres, scénarios, incidents simulés)
 *  - Maquette -> Backend : {prefix}/home/{zone}/{device}/status  (état réel, persisté en BDD Neon)
 *  - Global              : {prefix}/home/security/alarm, {prefix}/home/scenarios/active
 *  - Synchronisation     : {prefix}/home/system/sync/status -> le backend republie l'état des actionneurs
 */

// Les curseurs (variateur, volet...) génèrent des dizaines d'événements : on n'envoie que le dernier
const STATUS_DEBOUNCE_MS = 120;

type Payload = Record<string, unknown>;

const parsePayload = (raw: string, depth = 0): Payload => {
  const text = raw.trim();
  try {
    const v: unknown = JSON.parse(text);
    if (v && typeof v === 'object') return v as Payload;
    if (typeof v === 'string') {
      // Commande doublement encodée ("{\"state\":\"ON\"}") envoyée telle quelle par l'API
      return depth === 0 && v.trim().startsWith('{') ? parsePayload(v, 1) : { state: v.toUpperCase() };
    }
    if (typeof v === 'number' || typeof v === 'boolean') return { value: v };
  } catch {
    // Commande brute non JSON ("ON", "OPEN", "50"...)
  }
  const n = Number(text);
  return text !== '' && !Number.isNaN(n) ? { value: n } : { state: text.toUpperCase() };
};

const upper = (v: unknown) => (typeof v === 'string' ? v.toUpperCase() : undefined);
const num = (...vals: unknown[]) => {
  for (const v of vals) {
    const n = typeof v === 'string' ? Number(v) : v;
    if (typeof n === 'number' && !Number.isNaN(n)) return n;
  }
  return undefined;
};
const bool = (...vals: unknown[]) => {
  for (const v of vals) {
    if (typeof v === 'boolean') return v;
    if (typeof v === 'number') return v !== 0;
    const s = upper(v);
    if (s) return ['TRUE', 'ON', 'OPEN', 'TRIGGERED', 'DETECTED', 'ALERT', '1'].includes(s);
  }
  return undefined;
};

const ZONES = { salon: 'SALON', cuisine: 'CUISINE', chambre: 'CHAMBRE', garage: 'GARAGE' } as const;
type TopicZone = keyof typeof ZONES;

class MqttService {
  private client: MqttClient | null = null;
  private pending = new Map<string, { payload: object; timer: ReturnType<typeof setTimeout> }>();
  private getState: (() => HomeState) | null = null;

  /** Branché par le store à sa création. */
  public attach(getState: () => HomeState) {
    this.getState = getState;
  }

  private get store() {
    return this.getState!();
  }

  private get prefix() {
    return this.store.topicPrefix;
  }

  public init() {
    if (this.store.connectionMode === 'BROKER' && !this.client) this.connect();
  }

  public setMode(mode: 'MOCK' | 'BROKER') {
    this.store.setConnectionMode(mode);
    if (mode === 'BROKER') {
      this.connect();
    } else {
      this.disconnect();
      this.store.setMqttStatus('DISCONNECTED');
      this.store.addEvent('MQTT', 'Mode simulation locale : aucune communication avec le broker.', 'INFO', 'MQTT');
    }
  }

  public applyConfig(url: string, prefix: string) {
    this.store.setBrokerConfig(url, prefix);
    if (this.store.connectionMode === 'BROKER') {
      this.disconnect();
      this.connect();
    }
  }

  private connect() {
    this.disconnect();
    const { brokerUrl } = this.store;
    this.store.setMqttStatus('CONNECTING');
    this.store.addEvent('MQTT', `Connexion à HiveMQ (${brokerUrl})…`, 'INFO', 'MQTT');

    try {
      const clientId = `safehome_3d_${Math.random().toString(16).slice(2, 8)}`;
      const client = mqtt.connect(brokerUrl, {
        clientId,
        clean: true,
        connectTimeout: 7000,
        reconnectPeriod: 4000,
        keepalive: 30,
      });
      this.client = client;

      client.on('connect', () => {
        if (this.client !== client) return;
        const p = this.prefix;
        this.store.setMqttStatus('CONNECTED');
        this.store.addEvent('MQTT', `Connecté au broker (client ${clientId}).`, 'SUCCESS', 'MQTT');
        client.subscribe(
          [`${p}/home/+/+/set`, `${p}/home/security/alarm`, `${p}/home/scenarios/active`, `${p}/home/routines/+/run`],
          { qos: 1 },
          (err) => {
            if (err) {
              this.store.addEvent('MQTT', `Erreur de souscription : ${err.message}`, 'DANGER', 'MQTT');
              return;
            }
            this.requestSync();
          },
        );
      });

      client.on('message', (topic, payload) => this.handleMessage(topic, payload.toString()));

      client.on('reconnect', () => {
        if (this.client === client) this.store.setMqttStatus('CONNECTING');
      });

      client.on('error', (err) => {
        if (this.client !== client) return;
        this.store.setMqttStatus('ERROR');
        this.store.addEvent('MQTT', `Erreur broker : ${err.message}`, 'DANGER', 'MQTT');
      });

      client.on('close', () => {
        if (this.client === client && this.store.mqttStatus === 'CONNECTED') this.store.setMqttStatus('DISCONNECTED');
      });
    } catch (err) {
      this.store.setMqttStatus('ERROR');
      this.store.addEvent('MQTT', `Échec d'initialisation MQTT : ${(err as Error).message}`, 'DANGER', 'MQTT');
    }
  }

  private disconnect() {
    if (!this.client) return;
    const c = this.client;
    this.client = null;
    c.end(true);
  }

  /** Demande au backend de republier l'état des actionneurs stocké en BDD (topics /set). */
  public requestSync() {
    if (this.store.connectionMode !== 'BROKER' || !this.client?.connected) return;
    this.publishRaw('home/system/sync/status', { request: 'FULL_STATE', source: MAQUETTE_SOURCE });
  }

  /** Publie l'état d'un équipement (regroupé par topic pour limiter le trafic). */
  public publishStatus(key: DeviceKey, payload: object) {
    const prev = this.pending.get(key);
    if (prev) clearTimeout(prev.timer);
    const timer = setTimeout(() => {
      this.pending.delete(key);
      this.send(`home/${key}/status`, payload);
    }, STATUS_DEBOUNCE_MS);
    this.pending.set(key, { payload, timer });
  }

  /** Publie immédiatement un message global (alarme, scénario, synchronisation). */
  public publishRaw(subTopic: string, payload: object) {
    this.send(subTopic, payload);
  }

  private send(subTopic: string, payload: object) {
    const topic = `${this.prefix}/${subTopic}`;
    const body = JSON.stringify(payload);
    const online = this.store.connectionMode === 'BROKER' && this.client?.connected;
    this.store.addEvent(online ? 'MQTT OUT' : 'LOCAL', `${subTopic} → ${body}`, 'INFO', 'MQTT', topic);
    if (!online) return;
    this.client!.publish(topic, body, { qos: 1 }, (err) => {
      if (err) this.store.addEvent('MQTT OUT', `Échec de publication : ${err.message}`, 'DANGER', 'MQTT', topic);
    });
  }

  private handleMessage(topic: string, raw: string) {
    const relative = topic.startsWith(`${this.prefix}/`) ? topic.slice(this.prefix.length + 1) : topic;
    const parts = relative.split('/');
    if (parts[0] !== 'home') return;
    const data = parsePayload(raw);
    const st = this.store;

    // Messages globaux émis par nous-mêmes : ignorés pour éviter les doublons
    if (data.source === MAQUETTE_SOURCE || data.triggeredBy === MAQUETTE_SOURCE) return;

    st.addEvent('MQTT IN', `${relative} ← ${raw}`, 'INFO', 'MQTT', topic);

    if (parts[1] === 'security' && parts[2] === 'alarm') {
      const on = bool(data.alarm, data.state, data.value);
      if (on) st.triggerAlarm('remote');
      else if (st.security.alarm) st.resetAlerts();
      return;
    }

    if (parts[1] === 'scenarios' && parts[2] === 'active') {
      const name = upper(data.scenario) as PresetScenario | undefined;
      if (name === 'DEPART_ABSENCE' || name === 'NUIT' || name === 'SECURITE_INCENDIE') {
        st.runScenario(name, 'remote', typeof data.triggeredBy === 'string' ? data.triggeredBy : 'Backend');
      }
      return;
    }

    if (parts[1] === 'routines') {
      st.addEvent('ROUTINE', `Routine #${parts[2]} exécutée par le backend.`, 'SUCCESS', 'SCENARIO');
      return;
    }

    if (parts.length === 4 && parts[3] === 'set' && parts[1] in ZONES) {
      this.applyCommand(parts[1] as TopicZone, parts[2], data);
    }
  }

  /** Traduit un ordre /set du backend en action sur la maquette (qui renverra son /status). */
  private applyCommand(topicZone: TopicZone, device: string, d: Payload) {
    const st = this.store;
    const zone = ZONES[topicZone];
    const state = upper(d.state);

    if (typeof d.message === 'string') {
      st.addEvent('BACKEND', d.message, upper(d.severity) === 'CRITICAL' ? 'DANGER' : 'WARNING', 'ALERT');
    }

    switch (device) {
      case 'light': {
        const brightness = num(d.brightness, d.value);
        const current = st[ROOM_KEY[zone]].light;
        const on = state === 'TOGGLE' ? !current.on : state === 'ON' ? true : state === 'OFF' ? false : undefined;
        st.setLight(zone, { on, brightness });
        break;
      }
      case 'door':
      case 'lock': {
        if (zone !== 'SALON' && zone !== 'GARAGE') break;
        if (state === 'LOCKED' || state === 'LOCK') st.setDoor(zone, { locked: true });
        else if (state === 'UNLOCKED' || state === 'UNLOCK') st.setDoor(zone, { locked: false });
        else if (state === 'OPEN' || state === 'OPENED') st.setDoor(zone, { open: true });
        else if (state === 'CLOSED' || state === 'CLOSE') st.setDoor(zone, { open: false });
        else {
          const open = bool(d.open);
          const locked = bool(d.locked);
          st.setDoor(zone, { ...(open !== undefined && { open }), ...(locked !== undefined && { locked }) });
        }
        break;
      }
      case 'thermostat': {
        const targetTemp = num(d.target_temp, d.targetTemp, d.value);
        const m = upper(d.mode);
        const mode = m === 'AUTO' ? 'AUTO' : m === 'MANUAL' || m === 'MANUEL' ? 'MANUAL' : undefined;
        st.setThermostat({ ...(targetTemp !== undefined && { targetTemp }), ...(mode && { mode }) });
        break;
      }
      case 'shutter': {
        const position = num(d.position, d.value) ?? (state === 'OPEN' || state === 'UP' ? 100 : state === 'CLOSED' || state === 'DOWN' ? 0 : undefined);
        if (position !== undefined) st.setShutter(position);
        break;
      }
      case 'window': {
        const open = bool(d.open, d.state, d.value);
        if (open !== undefined) st.setWindow(open);
        break;
      }
      case 'pir':
      case 'motion': {
        if (zone === 'CUISINE') break;
        const motion = bool(d.motion, d.alert, d.value);
        if (motion !== undefined) st.setMotion(zone, motion);
        break;
      }
      case 'smoke': {
        const alert = bool(d.alert, d.value);
        if (alert !== undefined) st.setSmoke(alert, num(d.ppm));
        break;
      }
      case 'water': {
        const leak = bool(d.leak_detected, d.alert, d.value);
        if (leak !== undefined) st.setWaterLeak(leak);
        break;
      }
    }
  }
}

export const mqttService = new MqttService();
