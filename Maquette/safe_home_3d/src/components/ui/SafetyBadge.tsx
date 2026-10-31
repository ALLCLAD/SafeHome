import React from 'react';
import { ShieldCheck, ShieldAlert, Siren, TriangleAlert } from 'lucide-react';
import { useSecurity } from '../../store/useSecurity';
import { useHomeStore } from '../../store/useHomeStore';
import { glass } from './primitives';

/** Badge de sécurité global (Écran 2) : Sécurisé / Attention / Alerte critique. */
export const SafetyBadge: React.FC = () => {
  const { level, alarm, alerts } = useSecurity();
  const armed = useHomeStore((s) => s.security.armed);

  const cfg = {
    SECURE: { icon: ShieldCheck, label: 'Système sécurisé', tone: 'text-emerald-300', dot: 'bg-emerald-400', ring: 'ring-emerald-400/30' },
    WARNING: { icon: TriangleAlert, label: 'Attention', tone: 'text-amber-300', dot: 'bg-amber-400', ring: 'ring-amber-400/50' },
    CRITICAL: { icon: alarm ? Siren : ShieldAlert, label: alarm ? 'Sirène active' : 'Alerte critique', tone: 'text-rose-200', dot: 'bg-rose-500', ring: 'ring-rose-500/80 animate-alert-ring' },
  }[level];
  const Icon = cfg.icon;
  const message = alarm
    ? 'Verrouillage d’urgence en cours'
    : alerts.length
      ? alerts.length > 1
        ? `${alerts[0].message} (+${alerts.length - 1})`
        : alerts[0].message
      : armed
        ? 'Surveillance armée'
        : 'Aucun capteur déclenché';

  return (
    <div className={`pointer-events-auto flex items-center gap-2.5 rounded-2xl px-3 py-1.5 ring-1 ${glass} ${cfg.ring}`}>
      <span className="relative flex h-2.5 w-2.5">
        {level !== 'SECURE' && <span className={`absolute inline-flex h-full w-full animate-ping rounded-full opacity-70 ${cfg.dot}`} />}
        <span className={`relative inline-flex h-2.5 w-2.5 rounded-full ${cfg.dot}`} />
      </span>
      <Icon className={`h-4.5 w-4.5 shrink-0 ${cfg.tone}`} />
      <div className="leading-tight">
        <div className={`text-[11px] font-black uppercase tracking-wider ${cfg.tone}`}>{cfg.label}</div>
        <div className="max-w-56 truncate text-[10.5px] text-slate-300">{message}</div>
      </div>
    </div>
  );
};
