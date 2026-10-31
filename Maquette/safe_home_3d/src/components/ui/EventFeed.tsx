import React, { useMemo, useState } from 'react';
import { Trash } from 'lucide-react';
import { useHomeStore } from '../../store/useHomeStore';
import type { EventCategory } from '../../types/home.types';

const FILTERS: { id: 'ALL' | EventCategory; label: string }[] = [
  { id: 'ALL', label: 'Tout' },
  { id: 'ALERT', label: 'Alertes' },
  { id: 'SCENARIO', label: 'Scénarios' },
  { id: 'DEVICE', label: 'Équipements' },
  { id: 'MQTT', label: 'MQTT' },
];

const SEVERITY = {
  INFO: 'border-l-slate-500 text-slate-300',
  WARNING: 'border-l-amber-400 bg-amber-400/8 text-amber-200',
  DANGER: 'border-l-rose-500 bg-rose-500/12 text-rose-200',
  SUCCESS: 'border-l-emerald-400 bg-emerald-400/8 text-emerald-200',
};

/** Timeline horodatée des événements (capteurs, scénarios, trafic MQTT). */
export const EventFeed: React.FC = () => {
  const events = useHomeStore((s) => s.events);
  const clearEvents = useHomeStore((s) => s.clearEvents);
  const [filter, setFilter] = useState<'ALL' | EventCategory>('ALL');
  const visible = useMemo(() => (filter === 'ALL' ? events : events.filter((e) => e.category === filter)), [events, filter]);

  return (
    <div className="flex min-h-0 flex-1 flex-col">
      <div className="mb-2 flex items-center gap-1">
        <div className="flex flex-1 flex-wrap gap-1">
          {FILTERS.map((f) => (
            <button
              key={f.id}
              onClick={() => setFilter(f.id)}
              className={`rounded-md px-1.5 py-0.5 text-[10px] font-semibold transition ${filter === f.id ? 'bg-sky-500 text-white' : 'bg-white/6 text-slate-400 hover:text-white'}`}
            >
              {f.label}
            </button>
          ))}
        </div>
        <button onClick={clearEvents} title="Effacer le journal" className="rounded-md p-1 text-slate-500 transition hover:bg-white/10 hover:text-slate-200">
          <Trash className="h-3.5 w-3.5" />
        </button>
      </div>
      <div className="panel-scroll min-h-0 flex-1 space-y-1 overflow-y-auto pr-0.5 font-mono select-text">
        {visible.length === 0 ? (
          <div className="py-6 text-center text-[11px] italic text-slate-500">Aucun événement.</div>
        ) : (
          visible.map((ev) => (
            <div key={ev.id} className={`rounded-r border-l-2 py-1 pl-2 pr-1 text-[10.5px] leading-snug ${SEVERITY[ev.severity]}`}>
              <div className="mb-0.5 flex items-center justify-between text-[9px] text-slate-400">
                <span className="font-bold text-slate-300">{ev.source}</span>
                <span>{ev.timestamp}</span>
              </div>
              <div className="break-words">{ev.message}</div>
            </div>
          ))
        )}
      </div>
    </div>
  );
};
