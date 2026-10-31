import React from 'react';
import { BellRing, Flame, Moon, Plane, Radar, RotateCcw, Siren } from 'lucide-react';
import type { LucideIcon } from 'lucide-react';
import { SCENARIO_LABELS, useHomeStore } from '../../store/useHomeStore';
import { useSecurity } from '../../store/useSecurity';
import type { PresetScenario } from '../../types/home.types';
import { Switch } from './primitives';

const SCENARIOS: { id: PresetScenario; icon: LucideIcon; desc: string; accent: string }[] = [
  { id: 'DEPART_ABSENCE', icon: Plane, desc: 'Tout éteint, garage verrouillé, volet baissé, détecteurs armés', accent: 'from-sky-500/30 to-sky-500/5 text-sky-200' },
  { id: 'NUIT', icon: Moon, desc: 'Salon et cuisine éteints, entrée et garage verrouillés', accent: 'from-indigo-500/30 to-indigo-500/5 text-indigo-200' },
  { id: 'SECURITE_INCENDIE', icon: Flame, desc: 'Issues déverrouillées, volet ouvert pour évacuer', accent: 'from-orange-500/30 to-orange-500/5 text-orange-200' },
];

export const ScenarioPanel: React.FC = () => {
  const active = useHomeStore((s) => s.activeScenario);
  const armed = useHomeStore((s) => s.security.armed);
  const runScenario = useHomeStore((s) => s.runScenario);
  const setArmed = useHomeStore((s) => s.setArmed);
  const triggerAlarm = useHomeStore((s) => s.triggerAlarm);
  const resetAlerts = useHomeStore((s) => s.resetAlerts);
  const { level, alarm } = useSecurity();

  return (
    <div className="space-y-2">
      {SCENARIOS.map(({ id, icon: Icon, desc, accent }) => {
        const isActive = active?.name === id;
        return (
          <button
            key={id}
            onClick={() => runScenario(id)}
            className={`group flex w-full items-start gap-2.5 rounded-xl bg-gradient-to-br p-2.5 text-left ring-1 transition active:scale-[0.98] ${accent} ${isActive ? 'ring-white/40' : 'ring-white/5 hover:ring-white/20'}`}
          >
            <Icon className="mt-0.5 h-4.5 w-4.5 shrink-0" />
            <div className="min-w-0">
              <div className="flex items-center gap-1.5 text-[12px] font-bold text-white">
                {SCENARIO_LABELS[id]}
                {isActive && <span className="rounded bg-white/20 px-1 text-[9px] font-black uppercase">Actif</span>}
              </div>
              <div className="text-[10.5px] leading-snug text-slate-300">{desc}</div>
              {isActive && <div className="mt-0.5 text-[9.5px] text-slate-400">par {active.by} · {active.at}</div>}
            </div>
          </button>
        );
      })}

      <div className="flex items-center justify-between rounded-xl bg-white/[0.04] px-2.5 py-2 ring-1 ring-white/5">
        <div className="flex items-center gap-2 text-[12px] font-semibold text-slate-100">
          <Radar className={`h-4 w-4 ${armed ? 'text-emerald-300' : 'text-slate-500'}`} />
          Surveillance des mouvements
        </div>
        <Switch checked={armed} onChange={setArmed} tone="emerald" label="Armer la surveillance" />
      </div>

      <button
        onClick={() => triggerAlarm()}
        className="flex w-full items-center justify-center gap-2 rounded-xl bg-gradient-to-r from-rose-600 to-red-600 py-2.5 text-[12px] font-black uppercase tracking-wide text-white shadow-lg shadow-rose-900/40 transition hover:from-rose-500 hover:to-red-500 active:scale-[0.98]"
      >
        <Siren className="h-4 w-4" />
        Verrouillage d'urgence
      </button>
      {(level !== 'SECURE' || alarm) && (
        <button
          onClick={resetAlerts}
          className="flex w-full items-center justify-center gap-2 rounded-xl bg-white/8 py-2 text-[11px] font-bold text-slate-200 ring-1 ring-white/10 transition hover:bg-white/14"
        >
          {alarm ? <BellRing className="h-3.5 w-3.5 text-rose-300" /> : <RotateCcw className="h-3.5 w-3.5 text-sky-300" />}
          Acquitter les alertes
        </button>
      )}
    </div>
  );
};
