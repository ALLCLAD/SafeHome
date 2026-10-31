import React from 'react';
import type { LucideIcon } from 'lucide-react';

export const glass = 'bg-slate-950/72 backdrop-blur-md border border-white/10 shadow-[0_8px_30px_rgb(0_0_0/0.35)]';

export const Panel: React.FC<{ className?: string; children: React.ReactNode }> = ({ className = '', children }) => (
  <div className={`pointer-events-auto rounded-2xl ${glass} ${className}`}>{children}</div>
);

export const SectionTitle: React.FC<{ icon?: LucideIcon; children: React.ReactNode; right?: React.ReactNode }> = ({ icon: Icon, children, right }) => (
  <div className="flex items-center justify-between px-1 pb-1.5 pt-0.5">
    <div className="flex items-center gap-1.5 text-[10px] font-bold uppercase tracking-[0.16em] text-slate-400">
      {Icon && <Icon className="h-3.5 w-3.5" />}
      {children}
    </div>
    {right}
  </div>
);

export const Switch: React.FC<{ checked: boolean; onChange: (v: boolean) => void; tone?: 'amber' | 'sky' | 'emerald' | 'rose'; label: string }> = ({
  checked,
  onChange,
  tone = 'amber',
  label,
}) => {
  const on = { amber: 'bg-amber-400', sky: 'bg-sky-500', emerald: 'bg-emerald-500', rose: 'bg-rose-500' }[tone];
  return (
    <button
      role="switch"
      aria-checked={checked}
      aria-label={label}
      onClick={() => onChange(!checked)}
      className={`relative h-5 w-9 shrink-0 rounded-full transition-colors duration-200 ${checked ? on : 'bg-white/15'}`}
    >
      <span className={`absolute left-0 top-0.5 h-4 w-4 rounded-full bg-white shadow transition-transform duration-200 ${checked ? 'translate-x-4.5' : 'translate-x-0.5'}`} />
    </button>
  );
};

export const Slider: React.FC<{ value: number; min?: number; max?: number; step?: number; onChange: (v: number) => void; color?: string; label: string; disabled?: boolean }> = ({
  value,
  min = 0,
  max = 100,
  step = 1,
  onChange,
  color = '#f59e0b',
  label,
  disabled,
}) => (
  <input
    type="range"
    aria-label={label}
    min={min}
    max={max}
    step={step}
    value={value}
    disabled={disabled}
    onChange={(e) => onChange(Number(e.target.value))}
    className={`sh-range w-full ${disabled ? 'opacity-40' : ''}`}
    style={{ '--pct': `${((value - min) / (max - min)) * 100}%`, '--fill': color } as React.CSSProperties}
  />
);

export const Pill: React.FC<{ active?: boolean; onClick: () => void; children: React.ReactNode; tone?: 'sky' | 'amber' | 'emerald' | 'rose'; title?: string }> = ({
  active,
  onClick,
  children,
  tone = 'sky',
  title,
}) => {
  const on = {
    sky: 'bg-sky-500/90 text-white',
    amber: 'bg-amber-400 text-slate-950',
    emerald: 'bg-emerald-500 text-white',
    rose: 'bg-rose-500 text-white',
  }[tone];
  return (
    <button
      title={title}
      onClick={onClick}
      className={`flex items-center justify-center gap-1 rounded-lg px-2 py-1 text-[11px] font-semibold transition ${active ? on : 'bg-white/8 text-slate-300 hover:bg-white/14'}`}
    >
      {children}
    </button>
  );
};

export const DeviceRow: React.FC<{ icon: LucideIcon; iconClass?: string; title: string; subtitle?: React.ReactNode; right?: React.ReactNode; children?: React.ReactNode }> = ({
  icon: Icon,
  iconClass = 'text-slate-400',
  title,
  subtitle,
  right,
  children,
}) => (
  <div className="rounded-xl bg-white/[0.04] p-2 ring-1 ring-white/5">
    <div className="flex items-center gap-2">
      <div className="flex h-7 w-7 shrink-0 items-center justify-center rounded-lg bg-white/6">
        <Icon className={`h-4 w-4 transition-colors ${iconClass}`} />
      </div>
      <div className="min-w-0 flex-1">
        <div className="truncate text-[12px] font-semibold text-slate-100">{title}</div>
        {subtitle && <div className="truncate text-[10px] text-slate-400">{subtitle}</div>}
      </div>
      {right}
    </div>
    {children && <div className="mt-2 space-y-1.5">{children}</div>}
  </div>
);

export const StatusDot: React.FC<{ tone: 'ok' | 'warn' | 'danger' | 'idle' }> = ({ tone }) => {
  const c = { ok: 'bg-emerald-400', warn: 'bg-amber-400', danger: 'bg-rose-500', idle: 'bg-slate-500' }[tone];
  return <span className={`inline-block h-2 w-2 rounded-full ${c}`} />;
};
