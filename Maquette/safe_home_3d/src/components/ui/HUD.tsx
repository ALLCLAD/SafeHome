import React, { useState } from 'react';
import { ChevronLeft, ChevronRight, House, ListFilter, SlidersHorizontal, Sparkles, Terminal, Trees, TriangleAlert, FlaskConical } from 'lucide-react';
import { useHomeStore } from '../../store/useHomeStore';
import { useSecurity } from '../../store/useSecurity';
import type { FocusTarget } from '../../types/home.types';
import { TopBar } from './TopBar';
import { SafetyBadge } from './SafetyBadge';
import { DevicePanel } from './DevicePanel';
import { ScenarioPanel } from './ScenarioPanel';
import { SimulationPanel } from './SimulationPanel';
import { EventFeed } from './EventFeed';
import { RoomTags } from './RoomTags';
import { Panel, SectionTitle, glass } from './primitives';

const wide = () => typeof window !== 'undefined' && window.innerWidth >= 1100;

/** Dock latéral repliable : ne laisse qu'une poignée au bord de l'écran une fois fermé. */
const Dock: React.FC<{ side: 'left' | 'right'; title: string; icon: typeof SlidersHorizontal; children: React.ReactNode }> = ({ side, title, icon, children }) => {
  const [open, setOpen] = useState(wide);
  const left = side === 'left';
  const Chevron = open === left ? ChevronLeft : ChevronRight;
  const Icon = icon;

  return (
    <div className={`pointer-events-none absolute bottom-20 top-20 z-20 flex items-center ${left ? 'left-3' : 'right-3 flex-row-reverse'}`}>
      <div
        className={`flex h-full max-h-[min(640px,100%)] transition-all duration-300 ease-out ${
          open ? 'w-[296px] opacity-100' : `w-0 opacity-0 ${left ? '-translate-x-4' : 'translate-x-4'}`
        }`}
      >
        {open && (
          <Panel className="flex w-[296px] flex-col p-2.5">
            <SectionTitle icon={Icon}>{title}</SectionTitle>
            {children}
          </Panel>
        )}
      </div>
      <button
        onClick={() => setOpen((v) => !v)}
        title={open ? `Masquer « ${title} »` : `Afficher « ${title} »`}
        className={`pointer-events-auto mx-1 flex h-14 w-6 items-center justify-center rounded-full text-slate-300 transition hover:text-white ${glass}`}
      >
        {open ? <Chevron className="h-4 w-4" /> : <Icon className="h-3.5 w-3.5" />}
      </button>
    </div>
  );
};

const ControlCenter: React.FC = () => {
  const [tab, setTab] = useState<'scenarios' | 'simulation' | 'journal'>('scenarios');
  const tabs = [
    { id: 'scenarios', label: 'Scénarios', icon: Sparkles },
    { id: 'simulation', label: 'Simulation', icon: FlaskConical },
    { id: 'journal', label: 'Journal', icon: Terminal },
  ] as const;
  return (
    <div className="flex min-h-0 flex-1 flex-col">
      <div className="mb-2 grid grid-cols-3 gap-1 rounded-xl bg-white/5 p-1">
        {tabs.map(({ id, label, icon: Icon }) => (
          <button
            key={id}
            onClick={() => setTab(id)}
            className={`flex items-center justify-center gap-1 rounded-lg py-1 text-[10.5px] font-bold transition ${tab === id ? 'bg-sky-500 text-white shadow' : 'text-slate-400 hover:bg-white/10 hover:text-white'}`}
          >
            <Icon className="h-3 w-3" />
            {label}
          </button>
        ))}
      </div>
      <div className="panel-scroll flex min-h-0 flex-1 flex-col overflow-y-auto pr-0.5">
        {tab === 'scenarios' && <ScenarioPanel />}
        {tab === 'simulation' && <SimulationPanel />}
        {tab === 'journal' && <EventFeed />}
      </div>
    </div>
  );
};

const VIEWS: { id: FocusTarget; label: string }[] = [
  { id: 'ALL', label: 'Vue globale' },
  { id: 'SALON', label: 'Salon' },
  { id: 'CUISINE', label: 'Cuisine' },
  { id: 'CHAMBRE', label: 'Chambre' },
  { id: 'GARAGE', label: 'Garage' },
  { id: 'JARDIN', label: 'Jardin' },
];

const CameraBar: React.FC = () => {
  const focus = useHomeStore((s) => s.focus);
  const setFocus = useHomeStore((s) => s.setFocus);
  return (
    <nav className={`pointer-events-auto absolute bottom-3 left-1/2 z-20 flex -translate-x-1/2 gap-0.5 rounded-2xl p-1 ${glass}`}>
      {VIEWS.map(({ id, label }) => (
        <button
          key={id}
          onClick={() => setFocus(id)}
          className={`flex items-center gap-1 rounded-xl px-2.5 py-1 text-[11px] font-semibold transition ${
            focus === id ? 'bg-white text-slate-900' : 'text-slate-300 hover:bg-white/10 hover:text-white'
          }`}
        >
          {id === 'ALL' && <House className="h-3.5 w-3.5" />}
          {id === 'JARDIN' && <Trees className="h-3.5 w-3.5" />}
          <span className={id === 'ALL' ? 'hidden sm:inline' : ''}>{label}</span>
        </button>
      ))}
    </nav>
  );
};

/** Alerte critique : vignette rouge pulsée sur les bords + bandeau d'acquittement sous la barre du haut. */
const AlertOverlay: React.FC = () => {
  const { level, alerts, alarm } = useSecurity();
  const resetAlerts = useHomeStore((s) => s.resetAlerts);
  const setFocus = useHomeStore((s) => s.setFocus);
  if (level !== 'CRITICAL') return null;
  const critical = alerts.filter((a) => a.severity === 'CRITICAL');

  return (
    <>
      <div className="pointer-events-none absolute inset-0 z-10 animate-vignette shadow-[inset_0_0_140px_30px_rgb(225_29_72/0.55)]" />
      <div className="pointer-events-none absolute left-1/2 top-[68px] z-30 -translate-x-1/2 animate-slide-down">
        <div className="pointer-events-auto flex items-center gap-2 rounded-xl bg-rose-600/90 py-1.5 pl-3 pr-1.5 text-white shadow-lg shadow-rose-950/50 backdrop-blur-md">
          <TriangleAlert className="h-4 w-4 shrink-0" />
          <div className="flex flex-wrap gap-1 text-[11.5px] font-bold">
            {alarm && <span>Sirène d'urgence active</span>}
            {critical.map((a) => (
              <button key={a.message} onClick={() => setFocus(a.zone)} className="underline-offset-2 hover:underline">
                {alarm || critical.indexOf(a) > 0 ? '· ' : ''}
                {a.message}
              </button>
            ))}
          </div>
          <button onClick={resetAlerts} className="ml-1 rounded-lg bg-white/20 px-2 py-1 text-[10.5px] font-black uppercase tracking-wide transition hover:bg-white/30">
            Acquitter
          </button>
        </div>
      </div>
    </>
  );
};

export const HUD: React.FC = () => (
  <div className="pointer-events-none absolute inset-0 select-none">
    <RoomTags />
    <AlertOverlay />
    <TopBar />
    {/* Sur écran étroit, le badge passe sous la barre du haut */}
    <div className="absolute left-1/2 top-16 z-20 -translate-x-1/2 md:hidden">
      <SafetyBadge />
    </div>
    <Dock side="left" title="Pilotage des équipements" icon={SlidersHorizontal}>
      <DevicePanel />
    </Dock>
    <Dock side="right" title="Centre de contrôle" icon={ListFilter}>
      <ControlCenter />
    </Dock>
    <CameraBar />
  </div>
);
