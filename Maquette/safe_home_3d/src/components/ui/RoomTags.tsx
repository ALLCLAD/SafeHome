import React, { useEffect } from 'react';
import { AppWindow, Blinds, DoorOpen, Droplets, Flame, Lightbulb, Lock, LockOpen, Radar, Thermometer } from 'lucide-react';
import { useHomeStore } from '../../store/useHomeStore';
import { useSecurity } from '../../store/useSecurity';
import { labelBridge, labelElements } from '../../scene/labels';
import { ROOMS, ROOM_LABELS } from '../../scene/layout';
import type { RoomZone } from '../../types/home.types';

type Tone = 'amber' | 'red' | 'blue' | 'green' | 'slate';
const TONES: Record<Tone, string> = {
  amber: 'bg-amber-400/20 text-amber-200',
  red: 'bg-rose-500/25 text-rose-200',
  blue: 'bg-sky-500/25 text-sky-200',
  green: 'bg-emerald-500/20 text-emerald-200',
  slate: 'bg-white/10 text-slate-300',
};

const Chip: React.FC<{ tone?: Tone; children: React.ReactNode }> = ({ tone = 'slate', children }) => (
  <span className={`inline-flex items-center gap-0.5 rounded-md px-1 py-px text-[10px] font-semibold ${TONES[tone]}`}>{children}</span>
);

const ic = 'h-3 w-3';

const RoomChips: React.FC<{ zone: RoomZone }> = ({ zone }) => {
  const s = useHomeStore;
  const light = s((st) => (zone === 'SALON' ? st.livingRoom : zone === 'CUISINE' ? st.kitchen : zone === 'CHAMBRE' ? st.bedroom : st.garage).light);
  const temp = s((st) => st.livingRoom.thermostat.currentTemp);
  const salonDoor = s((st) => st.livingRoom.door);
  const garageDoor = s((st) => st.garage.door);
  const shutter = s((st) => st.bedroom.shutter.position);
  const windowOpen = s((st) => st.bedroom.window.open);
  const smoke = s((st) => st.kitchen.smoke);
  const leak = s((st) => st.kitchen.water.leakDetected);
  const motion = s((st) => (zone === 'SALON' ? st.livingRoom.pir.motion : zone === 'CHAMBRE' ? st.bedroom.pir.motion : zone === 'GARAGE' ? st.garage.pir.motion : false));
  const door = zone === 'SALON' ? salonDoor : zone === 'GARAGE' ? garageDoor : null;

  return (
    <span className="flex gap-0.5">
      <Chip tone={light.on ? 'amber' : 'slate'}>
        <Lightbulb className={ic} />
        {light.on ? `${light.brightness}%` : 'OFF'}
      </Chip>
      {zone === 'SALON' && (
        <Chip>
          <Thermometer className={ic} />
          {temp.toFixed(1)}°
        </Chip>
      )}
      {door && (
        <Chip tone={door.open ? 'blue' : door.locked ? 'green' : 'amber'}>
          {door.open ? <DoorOpen className={ic} /> : door.locked ? <Lock className={ic} /> : <LockOpen className={ic} />}
        </Chip>
      )}
      {zone === 'CHAMBRE' && (
        <Chip>
          <Blinds className={ic} />
          {shutter}%
        </Chip>
      )}
      {zone === 'CHAMBRE' && windowOpen && <Chip tone="amber"><AppWindow className={ic} /></Chip>}
      {zone === 'CUISINE' && smoke.alert && <Chip tone="red"><Flame className={ic} />{smoke.ppm}</Chip>}
      {zone === 'CUISINE' && leak && <Chip tone="blue"><Droplets className={ic} /></Chip>}
      {motion && <Chip tone="amber"><Radar className={ic} /></Chip>}
    </span>
  );
};

/** Étiquettes flottantes des pièces (positionnées par LabelProjector dans la scène 3D). */
export const RoomTags: React.FC = () => {
  const showLabels = useHomeStore((s) => s.showLabels);
  const focus = useHomeStore((s) => s.focus);
  const setFocus = useHomeStore((s) => s.setFocus);
  const { alerts } = useSecurity();

  useEffect(() => {
    if (showLabels) labelBridge.invalidate();
  }, [showLabels]);

  if (!showLabels) return null;

  return (
    <div className="pointer-events-none absolute inset-0 z-[5] overflow-hidden">
      {(Object.keys(ROOMS) as RoomZone[]).map((zone) => {
        const list = alerts.filter((a) => a.zone === zone);
        const ring = list.some((a) => a.severity === 'CRITICAL')
          ? 'ring-2 ring-rose-500/80 animate-alert-ring'
          : list.length
            ? 'ring-2 ring-amber-400/70'
            : focus === zone
              ? 'ring-1 ring-sky-400/70'
              : 'ring-1 ring-white/10';
        return (
          <button
            key={zone}
            ref={(el) => {
              if (el) labelElements.set(zone, el);
              else labelElements.delete(zone);
            }}
            onClick={() => setFocus(focus === zone ? 'ALL' : zone)}
            style={{ transform: 'translate3d(-9999px, 0, 0)' }}
            className={`pointer-events-auto absolute left-0 top-0 flex flex-col items-center gap-0.5 whitespace-nowrap rounded-xl bg-slate-950/75 px-2 py-1 shadow-lg backdrop-blur-sm transition-colors hover:bg-slate-900/90 ${ring}`}
          >
            <span className="text-[10px] font-black uppercase tracking-[0.14em] text-white">{ROOM_LABELS[zone]}</span>
            <RoomChips zone={zone} />
          </button>
        );
      })}
    </div>
  );
};
