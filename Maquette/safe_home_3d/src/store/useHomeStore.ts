import { create } from 'zustand';
import { persist } from 'zustand/middleware';
import type {
  DeviceKey,
  DoorState,
  HomeState,
  LightState,
  PresetScenario,
  RoomZone,
  TimeOfDay,
} from '../types/home.types';
import { mqttService } from '../services/mqttService';
import { DEFAULT_API_URL, DEFAULT_BROKER_URL, DEFAULT_TOPIC_PREFIX, MAQUETTE_SOURCE, ROOM_KEY } from './constants';

export { MAQUETTE_SOURCE, ROOM_KEY };

export const SCENARIO_LABELS: Record<PresetScenario, string> = {
  DEPART_ABSENCE: 'Départ / Absence',
  NUIT: 'Nuit',
  SECURITE_INCENDIE: 'Sécurité Incendie',
};

const ZONE_TOPIC: Record<RoomZone, string> = {
  SALON: 'salon',
  CUISINE: 'cuisine',
  CHAMBRE: 'chambre',
  GARAGE: 'garage',
};

const ZONE_LABEL: Record<RoomZone, string> = {
  SALON: 'Salon',
  CUISINE: 'Cuisine',
  CHAMBRE: 'Chambre',
  GARAGE: 'Garage',
};

// Un détecteur PIR réel retombe tout seul après quelques secondes sans mouvement
const PIR_RESET_MS = 12000;
const pirTimers: Partial<Record<RoomZone, ReturnType<typeof setTimeout>>> = {};

const now = () => new Date().toLocaleTimeString();
const clamp = (v: number, min: number, max: number) => Math.max(min, Math.min(max, v));
const defaultTimeOfDay = (): TimeOfDay => {
  const h = new Date().getHours();
  return h >= 7 && h < 19 ? 'DAY' : 'NIGHT';
};

// Payloads /status au format attendu par DeviceServiceImpl (même JSON que stateValue en BDD)
const lightPayload = (l: LightState) => ({ state: l.on ? 'ON' : 'OFF', brightness: l.brightness });
const doorPayload = (d: DoorState) => ({ state: d.locked ? 'LOCKED' : 'UNLOCKED', open: d.open });

const statusPayload = (s: HomeState, key: DeviceKey): object => {
  switch (key) {
    case 'salon/light': return lightPayload(s.livingRoom.light);
    case 'salon/door': return doorPayload(s.livingRoom.door);
    case 'salon/thermostat': {
      const t = s.livingRoom.thermostat;
      return { target_temp: t.targetTemp, current_temp: Number(t.currentTemp.toFixed(1)), mode: t.mode };
    }
    case 'salon/pir': return { motion: s.livingRoom.pir.motion };
    case 'cuisine/light': return lightPayload(s.kitchen.light);
    case 'cuisine/smoke': return { alert: s.kitchen.smoke.alert, ppm: s.kitchen.smoke.ppm };
    case 'cuisine/water': return { leak_detected: s.kitchen.water.leakDetected };
    case 'chambre/light': return lightPayload(s.bedroom.light);
    case 'chambre/shutter': return { position: s.bedroom.shutter.position };
    case 'chambre/window': return { open: s.bedroom.window.open };
    case 'chambre/pir': return { motion: s.bedroom.pir.motion };
    case 'garage/light': return lightPayload(s.garage.light);
    case 'garage/door': return doorPayload(s.garage.door);
    case 'garage/pir': return { motion: s.garage.pir.motion };
  }
};

export const useHomeStore = create<HomeState>()(
  persist(
    (set, get) => {
      // Publie l'état courant d'un équipement : la maquette est la source "terrain" du jumeau numérique
      const report = (key: DeviceKey) => mqttService.publishStatus(key, statusPayload(get(), key));

      return {
        connectionMode: 'BROKER',
        mqttStatus: 'DISCONNECTED',
        brokerUrl: DEFAULT_BROKER_URL,
        topicPrefix: DEFAULT_TOPIC_PREFIX,
        apiUrl: DEFAULT_API_URL,
        backendStatus: 'UNKNOWN',

        timeOfDay: defaultTimeOfDay(),
        focus: 'ALL',
        showLabels: true,

        livingRoom: {
          light: { on: false, brightness: 80 },
          door: { locked: true, open: false },
          thermostat: { targetTemp: 21, currentTemp: 20.5, mode: 'AUTO' },
          pir: { motion: false },
          airQualityPpm: 420,
          humidity: 48,
        },
        kitchen: {
          light: { on: false, brightness: 100 },
          smoke: { alert: false, ppm: 25 },
          water: { leakDetected: false },
        },
        bedroom: {
          light: { on: false, brightness: 60 },
          shutter: { position: 100 },
          window: { open: false },
          pir: { motion: false },
        },
        garage: {
          light: { on: false, brightness: 100 },
          door: { locked: true, open: false },
          pir: { motion: false },
        },
        security: { armed: false, alarm: false },
        activeScenario: null,

        events: [
          {
            id: 'init-1',
            timestamp: now(),
            source: 'SYSTÈME',
            message: 'Jumeau numérique SafeHome 3D initialisé.',
            severity: 'SUCCESS',
            category: 'SYSTEM',
          },
        ],

        setConnectionMode: (mode) => set({ connectionMode: mode }),
        setMqttStatus: (status) => set({ mqttStatus: status }),
        setBrokerConfig: (url, prefix) => set({ brokerUrl: url, topicPrefix: prefix }),
        setApiUrl: (url) => set({ apiUrl: url.replace(/\/+$/, '') }),
        setBackendStatus: (status) => set({ backendStatus: status }),

        setTimeOfDay: (t) => set({ timeOfDay: t }),
        setFocus: (f) => set({ focus: f }),
        toggleLabels: () => set((s) => ({ showLabels: !s.showLabels })),

        setLight: (zone, patch) => {
          const k = ROOM_KEY[zone];
          const cur = get()[k].light;
          const next: LightState = {
            on: patch.on ?? (patch.brightness !== undefined ? patch.brightness > 0 : cur.on),
            brightness: clamp(Math.round(patch.brightness ?? cur.brightness), 5, 100),
          };
          if (next.on === cur.on && next.brightness === cur.brightness) return;
          set((s) => ({ [k]: { ...s[k], light: next } }) as Partial<HomeState>);
          report(`${ZONE_TOPIC[zone]}/light` as DeviceKey);
        },

        setDoor: (zone, patch) => {
          const k = ROOM_KEY[zone];
          const cur = get()[k].door;
          const next: DoorState = { ...cur, ...patch };
          // Une porte verrouillée est forcément fermée, une porte ouverte forcément déverrouillée
          if (patch.locked === true) next.open = false;
          if (patch.open === true) next.locked = false;
          if (next.locked === cur.locked && next.open === cur.open) return;
          set((s) => ({ [k]: { ...s[k], door: next } }) as Partial<HomeState>);
          report(`${ZONE_TOPIC[zone]}/door` as DeviceKey);
          const label = zone === 'SALON' ? "Porte d'entrée" : 'Porte de garage';
          get().addEvent(
            label.toUpperCase(),
            `${label} ${next.open ? 'ouverte' : next.locked ? 'fermée et verrouillée' : 'fermée, déverrouillée'}.`,
            'INFO',
            'DEVICE',
          );
        },

        setThermostat: (patch) => {
          const cur = get().livingRoom.thermostat;
          const targetTemp = patch.targetTemp !== undefined ? clamp(Math.round(patch.targetTemp * 2) / 2, 12, 30) : cur.targetTemp;
          const mode = patch.mode ?? cur.mode;
          if (targetTemp === cur.targetTemp && mode === cur.mode) return;
          set((s) => ({ livingRoom: { ...s.livingRoom, thermostat: { ...cur, targetTemp, mode } } }));
          report('salon/thermostat');
        },

        setShutter: (position) => {
          const p = clamp(Math.round(position), 0, 100);
          if (p === get().bedroom.shutter.position) return;
          set((s) => ({ bedroom: { ...s.bedroom, shutter: { position: p } } }));
          report('chambre/shutter');
        },

        setWindow: (open) => {
          if (open === get().bedroom.window.open) return;
          set((s) => ({ bedroom: { ...s.bedroom, window: { open } } }));
          report('chambre/window');
          if (open) get().addEvent('FENÊTRE CHAMBRE', 'Ouverture de la fenêtre de la chambre détectée.', 'WARNING', 'ALERT');
        },

        setMotion: (zone, motion) => {
          const k = ROOM_KEY[zone] as 'livingRoom' | 'bedroom' | 'garage';
          clearTimeout(pirTimers[zone]);
          if (motion) pirTimers[zone] = setTimeout(() => get().setMotion(zone, false), PIR_RESET_MS);
          const cur = get()[k].pir;
          if (cur.motion === motion) return;
          set((s) => ({
            [k]: { ...s[k], pir: { motion, lastDetected: motion ? now() : cur.lastDetected } },
          }) as Partial<HomeState>);
          report(`${ZONE_TOPIC[zone]}/pir` as DeviceKey);
          if (motion) {
            const armed = get().security.armed;
            get().addEvent(
              armed ? 'INTRUSION' : `PIR ${ZONE_LABEL[zone].toUpperCase()}`,
              armed
                ? `Intrusion détectée : ${ZONE_LABEL[zone]} (surveillance armée) !`
                : `Mouvement détecté : ${ZONE_LABEL[zone]}.`,
              armed ? 'DANGER' : 'INFO',
              'ALERT',
            );
          }
        },

        setSmoke: (alert, ppm) => {
          const cur = get().kitchen.smoke;
          const finalPpm = Math.round(ppm ?? (alert ? 520 : 25));
          if (cur.alert === alert && cur.ppm === finalPpm) return;
          set((s) => ({ kitchen: { ...s.kitchen, smoke: { alert, ppm: finalPpm } } }));
          report('cuisine/smoke');
          if (alert && !cur.alert) {
            get().addEvent('ALERTE INCENDIE', `Fumée détectée en cuisine (${finalPpm} PPM) !`, 'DANGER', 'ALERT');
            // Règle Si/Alors du cahier des charges : fumée -> scénario Sécurité Incendie
            get().runScenario('SECURITE_INCENDIE', 'local', 'AUTO (détecteur de fumée)');
          }
        },

        setWaterLeak: (leak) => {
          if (leak === get().kitchen.water.leakDetected) return;
          set((s) => ({ kitchen: { ...s.kitchen, water: { leakDetected: leak } } }));
          report('cuisine/water');
          if (leak) get().addEvent("FUITE D'EAU", "Fuite d'eau détectée sous l'évier de la cuisine !", 'DANGER', 'ALERT');
        },

        setAirQuality: (ppm) => {
          set((s) => ({ livingRoom: { ...s.livingRoom, airQualityPpm: Math.round(ppm) } }));
          if (ppm > 1000) get().addEvent('QUALITÉ AIR', `CO₂ élevé au salon (${Math.round(ppm)} PPM).`, 'WARNING', 'ALERT');
        },

        setArmed: (armed) => {
          if (armed === get().security.armed) return;
          set((s) => ({ security: { ...s.security, armed } }));
          get().addEvent(
            'SURVEILLANCE',
            armed ? 'Détecteurs de mouvement armés.' : 'Surveillance désarmée.',
            armed ? 'SUCCESS' : 'INFO',
            'SCENARIO',
          );
        },

        triggerAlarm: (origin = 'local') => {
          const st = get();
          // Spécification Écran 2 : fermer le volet, verrouiller toutes les portes, sirène virtuelle
          st.setShutter(0);
          st.setDoor('SALON', { locked: true });
          st.setDoor('GARAGE', { locked: true });
          set((s) => ({ security: { ...s.security, alarm: true } }));
          if (origin === 'local') {
            mqttService.publishRaw('home/security/alarm', { alarm: 'TRIGGERED', mode: 'EMERGENCY', source: MAQUETTE_SOURCE });
          }
          st.addEvent(
            'URGENCE',
            `Verrouillage général${origin === 'remote' ? ' (ordre backend)' : ''} : portes verrouillées, volet baissé, sirène active.`,
            'DANGER',
            'ALERT',
          );
        },

        runScenario: (name, origin = 'local', by = MAQUETTE_SOURCE) => {
          const st = get();
          // En "remote", le backend envoie lui-même les ordres /set de chaque équipement :
          // on ne rejoue donc que l'état de surveillance, sans republier les actions.
          if (origin === 'local') {
            switch (name) {
              case 'DEPART_ABSENCE':
                (['SALON', 'CUISINE', 'CHAMBRE', 'GARAGE'] as RoomZone[]).forEach((z) => st.setLight(z, { on: false }));
                st.setDoor('GARAGE', { locked: true });
                st.setShutter(0);
                break;
              case 'NUIT':
                st.setLight('SALON', { on: false });
                st.setLight('CUISINE', { on: false });
                st.setDoor('SALON', { locked: true });
                st.setDoor('GARAGE', { locked: true });
                break;
              case 'SECURITE_INCENDIE':
                st.setDoor('SALON', { locked: false });
                st.setDoor('GARAGE', { locked: false });
                st.setShutter(100);
                break;
            }
            mqttService.publishRaw('home/scenarios/active', { scenario: name, triggeredBy: MAQUETTE_SOURCE });
          }
          if (name === 'DEPART_ABSENCE') st.setArmed(true);
          else if (name === 'SECURITE_INCENDIE') st.setArmed(false);
          // Confirmation par le backend d'un scénario déjà lancé localement : pas de doublon dans le journal
          const prev = st.activeScenario;
          const echo = origin === 'remote' && prev?.name === name && Date.now() - prev.ts < 10000;
          set({ activeScenario: { name, by: echo ? prev.by : by, at: echo ? prev.at : now(), ts: Date.now() } });
          if (echo) return;
          st.addEvent('SCÉNARIO', `Mode « ${SCENARIO_LABELS[name]} » activé par ${by}.`, 'SUCCESS', 'SCENARIO');
        },

        resetAlerts: () => {
          const st = get();
          st.setSmoke(false, 25);
          st.setWaterLeak(false);
          (['SALON', 'CHAMBRE', 'GARAGE'] as const).forEach((z) => st.setMotion(z, false));
          st.setWindow(false);
          st.setAirQuality(420);
          if (st.security.alarm) {
            set((s) => ({ security: { ...s.security, alarm: false } }));
            mqttService.publishRaw('home/security/alarm', { alarm: 'OFF', source: MAQUETTE_SOURCE });
          }
          st.addEvent('SÉCURITÉ', 'Alertes acquittées, capteurs revenus à la normale.', 'SUCCESS', 'ALERT');
        },

        addEvent: (source, message, severity = 'INFO', category = 'SYSTEM', topic) => {
          const ev = {
            id: `${Date.now()}-${Math.random().toString(36).slice(2, 6)}`,
            timestamp: now(),
            source,
            message,
            severity,
            category,
            topic,
          };
          set((s) => ({ events: [ev, ...s.events].slice(0, 80) }));
        },

        clearEvents: () => set({ events: [] }),
      };
    },
    {
      name: 'safehome-3d-settings',
      // Seuls les réglages sont persistés : l'état des équipements vient du broker
      partialize: (s) => ({
        connectionMode: s.connectionMode,
        brokerUrl: s.brokerUrl,
        topicPrefix: s.topicPrefix,
        apiUrl: s.apiUrl,
        showLabels: s.showLabels,
      }),
    },
  ),
);

// Le service MQTT lit l'état via ce lien (pas d'import du store côté service : aucun cycle de modules)
mqttService.attach(useHomeStore.getState);

// Simulation lente de la température ambiante vers la consigne (inertie thermique)
let ticker: ReturnType<typeof setInterval> | undefined;
export const startThermalSimulation = () => {
  if (ticker) return;
  ticker = setInterval(() => {
    const { livingRoom } = useHomeStore.getState();
    const t = livingRoom.thermostat;
    const diff = t.targetTemp - t.currentTemp;
    if (Math.abs(diff) < 0.05) return;
    const currentTemp = t.currentTemp + Math.sign(diff) * Math.min(Math.abs(diff), 0.1);
    useHomeStore.setState({ livingRoom: { ...livingRoom, thermostat: { ...t, currentTemp } } });
  }, 4000);
};
