import React, { useState } from 'react';
import { ExternalLink, Moon, Server, Settings, Sun, Tags, Wifi, WifiOff } from 'lucide-react';
import { useHomeStore } from '../../store/useHomeStore';
import { mqttService } from '../../services/mqttService';
import { pingBackend } from '../../services/backendService';
import { SafetyBadge } from './SafetyBadge';
import { Panel, StatusDot, glass } from './primitives';

const DayNightToggle: React.FC = () => {
  const timeOfDay = useHomeStore((s) => s.timeOfDay);
  const setTimeOfDay = useHomeStore((s) => s.setTimeOfDay);
  const night = timeOfDay === 'NIGHT';
  return (
    <button
      onClick={() => setTimeOfDay(night ? 'DAY' : 'NIGHT')}
      title={night ? 'Passer en journée' : 'Passer en nuit'}
      aria-label="Basculer jour / nuit"
      className="relative flex h-8 w-16 items-center rounded-full bg-gradient-to-r from-sky-300/30 to-indigo-500/30 p-1 ring-1 ring-white/10 transition"
    >
      <span
        className={`flex h-6 w-6 items-center justify-center rounded-full shadow-md transition-all duration-500 ${
          night ? 'translate-x-8 bg-indigo-950 text-indigo-200' : 'translate-x-0 bg-amber-300 text-amber-900'
        }`}
      >
        {night ? <Moon className="h-3.5 w-3.5" /> : <Sun className="h-3.5 w-3.5" />}
      </span>
    </button>
  );
};

const BrokerSettings: React.FC<{ onClose: () => void }> = ({ onClose }) => {
  const brokerUrl = useHomeStore((s) => s.brokerUrl);
  const topicPrefix = useHomeStore((s) => s.topicPrefix);
  const mode = useHomeStore((s) => s.connectionMode);
  const apiUrl = useHomeStore((s) => s.apiUrl);
  const setApiUrl = useHomeStore((s) => s.setApiUrl);
  const [url, setUrl] = useState(brokerUrl);
  const [api, setApi] = useState(apiUrl);
  const [prefix, setPrefix] = useState(topicPrefix);

  return (
    <Panel className="absolute right-0 top-11 z-50 w-80 animate-slide-down p-3">
      <h4 className="mb-2 text-[11px] font-bold uppercase tracking-wider text-white">Broker MQTT (HiveMQ)</h4>
      <form
        className="space-y-2.5 text-xs"
        onSubmit={(e) => {
          e.preventDefault();
          mqttService.applyConfig(url.trim(), prefix.trim());
          if (api.trim() !== apiUrl) {
            setApiUrl(api.trim());
            useHomeStore.getState().setBackendStatus('UNKNOWN');
            void pingBackend();
          }
          onClose();
        }}
      >
        <label className="block">
          <span className="mb-1 block text-[10px] text-slate-400">URL WebSocket</span>
          <input value={url} onChange={(e) => setUrl(e.target.value)} className="w-full rounded-lg border border-white/10 bg-slate-900 px-2 py-1.5 font-mono text-[11px] text-slate-200 outline-none focus:border-sky-500" />
        </label>
        <label className="block">
          <span className="mb-1 block text-[10px] text-slate-400">Préfixe des topics (identique au backend)</span>
          <input value={prefix} onChange={(e) => setPrefix(e.target.value)} className="w-full rounded-lg border border-white/10 bg-slate-900 px-2 py-1.5 font-mono text-[11px] text-slate-200 outline-none focus:border-sky-500" />
        </label>
        <label className="block">
          <span className="mb-1 flex items-center justify-between text-[10px] text-slate-400">
            API backend (Render)
            <a href={`${apiUrl}/swagger-ui/index.html`} target="_blank" rel="noreferrer" className="flex items-center gap-0.5 text-sky-400 hover:text-sky-300">
              Swagger <ExternalLink className="h-3 w-3" />
            </a>
          </span>
          <input value={api} onChange={(e) => setApi(e.target.value)} className="w-full rounded-lg border border-white/10 bg-slate-900 px-2 py-1.5 font-mono text-[11px] text-slate-200 outline-none focus:border-sky-500" />
        </label>
        <div className="flex items-center justify-between rounded-lg bg-white/5 px-2 py-1.5">
          <span className="text-[11px] text-slate-300">Simulation locale (sans broker)</span>
          <button
            type="button"
            onClick={() => mqttService.setMode(mode === 'BROKER' ? 'MOCK' : 'BROKER')}
            className={`rounded-md px-2 py-0.5 text-[10px] font-bold ${mode === 'MOCK' ? 'bg-amber-400 text-slate-950' : 'bg-white/10 text-slate-300'}`}
          >
            {mode === 'MOCK' ? 'ACTIVE' : 'INACTIVE'}
          </button>
        </div>
        <div className="flex justify-end gap-2 pt-1">
          <button type="button" onClick={onClose} className="rounded-lg bg-white/8 px-3 py-1 text-slate-300 hover:bg-white/14">Fermer</button>
          <button type="submit" className="rounded-lg bg-sky-600 px-3 py-1 font-semibold text-white hover:bg-sky-500">Appliquer</button>
        </div>
      </form>
    </Panel>
  );
};

const BACKEND_LABEL = { UNKNOWN: 'API : vérification…', WAKING: 'API Render : réveil (≈ 1 min)…', ONLINE: 'API Render en ligne', OFFLINE: 'API injoignable' } as const;

export const TopBar: React.FC = () => {
  const mode = useHomeStore((s) => s.connectionMode);
  const status = useHomeStore((s) => s.mqttStatus);
  const showLabels = useHomeStore((s) => s.toggleLabels);
  const labels = useHomeStore((s) => s.showLabels);
  const backend = useHomeStore((s) => s.backendStatus);
  const [settings, setSettings] = useState(false);

  const backendTone = backend === 'ONLINE' ? 'ok' : backend === 'OFFLINE' ? 'danger' : 'warn';
  const tone = mode === 'MOCK' ? 'idle' : status === 'CONNECTED' ? 'ok' : status === 'CONNECTING' ? 'warn' : 'danger';
  const statusLabel =
    mode === 'MOCK' ? 'Simulation locale' : { CONNECTED: 'HiveMQ connecté', CONNECTING: 'Connexion…', DISCONNECTED: 'Déconnecté', ERROR: 'Erreur broker' }[status];

  return (
    <header className="pointer-events-none absolute inset-x-3 top-3 z-30 flex items-start justify-between gap-3">
      {/* Gauche : identité + état de la liaison IoT */}
      <div className={`pointer-events-auto flex items-center gap-2.5 rounded-2xl px-2.5 py-1.5 ${glass}`}>
        <div className="flex h-8 w-8 items-center justify-center rounded-xl bg-gradient-to-br from-sky-400 to-indigo-600 text-[13px] font-black text-white">SH</div>
        <div className="leading-tight">
          <div className="text-[12px] font-extrabold tracking-wide text-white">SafeHome · Jumeau 3D</div>
          <div className="flex items-center gap-1.5 text-[10px] text-slate-400">
            <StatusDot tone={tone} />
            {mode === 'BROKER' ? <Wifi className="h-3 w-3" /> : <WifiOff className="h-3 w-3" />}
            {statusLabel}
          </div>
          <div className="flex items-center gap-1.5 text-[10px] text-slate-400" title="Backend Spring Boot (Render)">
            <StatusDot tone={backendTone} />
            <Server className="h-3 w-3" />
            {BACKEND_LABEL[backend]}
          </div>
        </div>
      </div>

      {/* Centre : badge de sécurité */}
      <div className="hidden md:block">
        <SafetyBadge />
      </div>

      {/* Droite : affichage & réglages */}
      <div className={`pointer-events-auto relative flex items-center gap-1.5 rounded-2xl p-1.5 ${glass}`}>
        <DayNightToggle />
        <button
          onClick={showLabels}
          title={labels ? 'Masquer les étiquettes' : 'Afficher les étiquettes'}
          className={`rounded-xl p-1.5 transition ${labels ? 'bg-sky-500/25 text-sky-200' : 'text-slate-400 hover:bg-white/10'}`}
        >
          <Tags className="h-4 w-4" />
        </button>
        <button onClick={() => setSettings((v) => !v)} title="Réglages MQTT" className="rounded-xl p-1.5 text-slate-400 transition hover:bg-white/10 hover:text-white">
          <Settings className="h-4 w-4" />
        </button>
        {settings && <BrokerSettings onClose={() => setSettings(false)} />}
      </div>
    </header>
  );
};
