import { useHomeStore } from '../store/useHomeStore';
import { mqttService } from './mqttService';

/**
 * Lien avec le backend Spring Boot déployé sur Render.
 * Les commandes passent par MQTT (HiveMQ), mais l'instance gratuite de Render s'endort après
 * 15 min sans requête HTTP : son abonné MQTT est alors coupé. La maquette la réveille donc
 * à l'ouverture, puis la maintient éveillée tant que l'onglet est visible.
 */

const KEEP_ALIVE_MS = 10 * 60 * 1000;
const COLD_START_TIMEOUT_MS = 75_000; // un démarrage à froid Render prend souvent 30 à 60 s
const WAKING_HINT_MS = 2500;

let timer: ReturnType<typeof setInterval> | undefined;
let inFlight = false;

export const pingBackend = async () => {
  if (inFlight) return;
  inFlight = true;
  const st = useHomeStore.getState();
  const wasOnline = st.backendStatus === 'ONLINE';
  const waking = setTimeout(() => useHomeStore.getState().setBackendStatus('WAKING'), WAKING_HINT_MS);
  const ctrl = new AbortController();
  const abort = setTimeout(() => ctrl.abort(), COLD_START_TIMEOUT_MS);

  try {
    const res = await fetch(`${st.apiUrl}/api/health`, { signal: ctrl.signal, cache: 'no-store' });
    if (!res.ok) throw new Error(`HTTP ${res.status}`);
    const body = (await res.json()) as { mqttTopicPrefix?: string };
    const s = useHomeStore.getState();
    s.setBackendStatus('ONLINE');
    if (!wasOnline) {
      s.addEvent('BACKEND', `API Render en ligne (${s.apiUrl}).`, 'SUCCESS', 'SYSTEM');
      // Le backend vient peut-être de redémarrer : on lui redemande l'état des équipements
      mqttService.requestSync();
    }
    if (body.mqttTopicPrefix && body.mqttTopicPrefix !== s.topicPrefix) {
      s.addEvent(
        'BACKEND',
        `Préfixe MQTT différent : backend « ${body.mqttTopicPrefix} », maquette « ${s.topicPrefix} ». Les commandes ne passeront pas.`,
        'WARNING',
        'SYSTEM',
      );
    }
  } catch (err) {
    const s = useHomeStore.getState();
    const previous = s.backendStatus;
    s.setBackendStatus('OFFLINE');
    if (previous !== 'OFFLINE') {
      s.addEvent('BACKEND', `API injoignable (${s.apiUrl}) : ${(err as Error).message}`, 'WARNING', 'SYSTEM');
    }
  } finally {
    clearTimeout(waking);
    clearTimeout(abort);
    inFlight = false;
  }
};

export const startBackendMonitor = () => {
  if (timer) return;
  void pingBackend();
  timer = setInterval(() => {
    if (document.visibilityState === 'visible') void pingBackend();
  }, KEEP_ALIVE_MS);
  document.addEventListener('visibilitychange', () => {
    if (document.visibilityState === 'visible' && useHomeStore.getState().backendStatus !== 'ONLINE') void pingBackend();
  });
};
