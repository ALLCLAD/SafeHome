import React from 'react';
import {
  AppWindow,
  Blinds,
  DoorClosed,
  DoorOpen,
  Droplets,
  Flame,
  Lightbulb,
  LightbulbOff,
  Lock,
  LockOpen,
  Minus,
  Plus,
  Radar,
  Thermometer,
  Warehouse,
  Wind,
} from 'lucide-react';
import { ROOM_KEY, useHomeStore } from '../../store/useHomeStore';
import { AIR_QUALITY_LIMIT } from '../../store/useSecurity';
import type { RoomZone } from '../../types/home.types';
import { DeviceRow, Pill, Slider, Switch } from './primitives';

const LightControl: React.FC<{ zone: RoomZone; title: string; dimmer?: boolean }> = ({ zone, title, dimmer }) => {
  const light = useHomeStore((s) => s[ROOM_KEY[zone]].light);
  const setLight = useHomeStore((s) => s.setLight);
  return (
    <DeviceRow
      icon={light.on ? Lightbulb : LightbulbOff}
      iconClass={light.on ? 'text-amber-300 drop-shadow-[0_0_6px_rgb(251_191_36/0.8)]' : 'text-slate-500'}
      title={title}
      subtitle={light.on ? (dimmer ? `Allumée · ${light.brightness}%` : 'Allumée') : 'Éteinte'}
      right={<Switch checked={light.on} onChange={(on) => setLight(zone, { on })} label={title} />}
    >
      {dimmer && <Slider value={light.brightness} min={5} onChange={(v) => setLight(zone, { brightness: v })} label={`Intensité ${title}`} disabled={!light.on} />}
    </DeviceRow>
  );
};

const DoorControl: React.FC<{ zone: 'SALON' | 'GARAGE' }> = ({ zone }) => {
  const door = useHomeStore((s) => (zone === 'SALON' ? s.livingRoom.door : s.garage.door));
  const setDoor = useHomeStore((s) => s.setDoor);
  const garage = zone === 'GARAGE';
  const title = garage ? 'Porte de garage' : "Porte d'entrée";
  const state = door.open ? 'Ouverte' : door.locked ? 'Fermée · verrouillée' : 'Fermée · déverrouillée';
  return (
    <DeviceRow
      icon={garage ? Warehouse : door.open ? DoorOpen : DoorClosed}
      iconClass={door.open ? 'text-sky-300' : door.locked ? 'text-emerald-300' : 'text-amber-300'}
      title={title}
      subtitle={state}
    >
      <div className="grid grid-cols-2 gap-1.5">
        <Pill active={door.open} tone="sky" onClick={() => setDoor(zone, { open: !door.open })}>
          {door.open ? <DoorClosed className="h-3.5 w-3.5" /> : <DoorOpen className="h-3.5 w-3.5" />}
          {door.open ? 'Fermer' : 'Ouvrir'}
        </Pill>
        <Pill active={door.locked} tone="emerald" onClick={() => setDoor(zone, { locked: !door.locked })}>
          {door.locked ? <Lock className="h-3.5 w-3.5" /> : <LockOpen className="h-3.5 w-3.5" />}
          {door.locked ? 'Verrouillée' : 'Verrouiller'}
        </Pill>
      </div>
    </DeviceRow>
  );
};

const ThermostatControl: React.FC = () => {
  const t = useHomeStore((s) => s.livingRoom.thermostat);
  const setThermostat = useHomeStore((s) => s.setThermostat);
  const diff = t.targetTemp - t.currentTemp;
  const trend = diff > 0.2 ? 'Chauffe' : diff < -0.2 ? 'Refroidit' : 'Consigne atteinte';
  return (
    <DeviceRow icon={Thermometer} iconClass={diff > 0.2 ? 'text-orange-300' : diff < -0.2 ? 'text-sky-300' : 'text-emerald-300'} title="Thermostat" subtitle={`Ambiance ${t.currentTemp.toFixed(1)}°C · ${trend}`}>
      <div className="flex items-center gap-2">
        <button aria-label="Baisser la consigne" onClick={() => setThermostat({ targetTemp: t.targetTemp - 0.5 })} className="rounded-lg bg-white/8 p-1.5 text-sky-300 hover:bg-white/14">
          <Minus className="h-3.5 w-3.5" />
        </button>
        <div className="flex-1 text-center font-mono text-lg font-bold text-white">{t.targetTemp.toFixed(1)}°</div>
        <button aria-label="Monter la consigne" onClick={() => setThermostat({ targetTemp: t.targetTemp + 0.5 })} className="rounded-lg bg-white/8 p-1.5 text-orange-300 hover:bg-white/14">
          <Plus className="h-3.5 w-3.5" />
        </button>
      </div>
      <div className="grid grid-cols-2 gap-1.5">
        <Pill active={t.mode === 'AUTO'} onClick={() => setThermostat({ mode: 'AUTO' })}>Auto</Pill>
        <Pill active={t.mode === 'MANUAL'} onClick={() => setThermostat({ mode: 'MANUAL' })}>Manuel</Pill>
      </div>
    </DeviceRow>
  );
};

const ShutterControl: React.FC = () => {
  const position = useHomeStore((s) => s.bedroom.shutter.position);
  const setShutter = useHomeStore((s) => s.setShutter);
  return (
    <DeviceRow icon={Blinds} iconClass="text-sky-300" title="Volet roulant" subtitle={position === 0 ? 'Fermé' : position === 100 ? 'Ouvert' : `Ouvert à ${position}%`}>
      <Slider value={position} onChange={setShutter} color="#38bdf8" label="Position du volet" />
      <div className="grid grid-cols-3 gap-1.5">
        {[0, 50, 100].map((p) => (
          <Pill key={p} active={position === p} onClick={() => setShutter(p)}>
            {p === 0 ? 'Fermer' : p === 100 ? 'Ouvrir' : '50 %'}
          </Pill>
        ))}
      </div>
    </DeviceRow>
  );
};

const SensorRow: React.FC<{ icon: typeof Radar; title: string; on: boolean; onText: string; offText: string; tone?: 'amber' | 'rose' | 'sky' }> = ({ icon, title, on, onText, offText, tone = 'amber' }) => {
  const c = { amber: 'text-amber-300', rose: 'text-rose-400', sky: 'text-sky-300' }[tone];
  return (
    <DeviceRow
      icon={icon}
      iconClass={on ? c : 'text-slate-500'}
      title={title}
      right={<span className={`rounded-md px-1.5 py-0.5 text-[10px] font-bold ${on ? `bg-white/10 ${c}` : 'bg-white/5 text-slate-400'}`}>{on ? onText : offText}</span>}
    />
  );
};

const RoomHeader: React.FC<{ children: React.ReactNode }> = ({ children }) => (
  <div className="px-1 pb-1 pt-2 text-[10px] font-bold uppercase tracking-[0.16em] text-slate-500 first:pt-0">{children}</div>
);

const SalonSection: React.FC = () => {
  const pir = useHomeStore((s) => s.livingRoom.pir);
  const air = useHomeStore((s) => s.livingRoom.airQualityPpm);
  const humidity = useHomeStore((s) => s.livingRoom.humidity);
  return (
    <>
      <LightControl zone="SALON" title="Éclairage salon" dimmer />
      <DoorControl zone="SALON" />
      <ThermostatControl />
      <SensorRow icon={Radar} title="Détecteur de mouvement" on={pir.motion} onText="MOUVEMENT" offText={pir.lastDetected ? `Calme · ${pir.lastDetected}` : 'Calme'} />
      <SensorRow icon={Wind} title={`Air ${air} PPM · Humidité ${humidity}%`} on={air > AIR_QUALITY_LIMIT} onText="DÉGRADÉ" offText="BON" />
    </>
  );
};

const CuisineSection: React.FC = () => {
  const smoke = useHomeStore((s) => s.kitchen.smoke);
  const leak = useHomeStore((s) => s.kitchen.water.leakDetected);
  return (
    <>
      <LightControl zone="CUISINE" title="Éclairage cuisine" />
      <SensorRow icon={Flame} title={`Détecteur de fumée · ${smoke.ppm} PPM`} on={smoke.alert} onText="INCENDIE" offText="OK" tone="rose" />
      <SensorRow icon={Droplets} title="Capteur de fuite d'eau" on={leak} onText="FUITE" offText="SEC" tone="sky" />
    </>
  );
};

const ChambreSection: React.FC = () => {
  const windowOpen = useHomeStore((s) => s.bedroom.window.open);
  const pir = useHomeStore((s) => s.bedroom.pir.motion);
  return (
    <>
      <LightControl zone="CHAMBRE" title="Éclairage chambre" dimmer />
      <ShutterControl />
      <SensorRow icon={AppWindow} title="Capteur d'ouverture fenêtre" on={windowOpen} onText="OUVERTE" offText="FERMÉE" />
      <SensorRow icon={Radar} title="Détecteur de mouvement" on={pir} onText="MOUVEMENT" offText="Calme" />
    </>
  );
};

const GarageSection: React.FC = () => {
  const pir = useHomeStore((s) => s.garage.pir.motion);
  return (
    <>
      <LightControl zone="GARAGE" title="Éclairage garage" />
      <DoorControl zone="GARAGE" />
      <SensorRow icon={Radar} title="Détecteur de mouvement" on={pir} onText="MOUVEMENT" offText="Calme" />
    </>
  );
};

const SECTIONS: Record<RoomZone, { label: string; Comp: React.FC }> = {
  SALON: { label: 'Salon', Comp: SalonSection },
  CUISINE: { label: 'Cuisine', Comp: CuisineSection },
  CHAMBRE: { label: 'Chambre', Comp: ChambreSection },
  GARAGE: { label: 'Garage', Comp: GarageSection },
};

/** Contenu du panneau de gauche : la pièce sélectionnée, ou toutes les pièces en vue globale. */
export const DevicePanel: React.FC = () => {
  const focus = useHomeStore((s) => s.focus);
  const setFocus = useHomeStore((s) => s.setFocus);
  const zones = (focus === 'ALL' || focus === 'JARDIN' ? Object.keys(SECTIONS) : [focus]) as RoomZone[];

  return (
    <div className="flex min-h-0 flex-1 flex-col">
      <div className="mb-2 grid grid-cols-5 gap-1 rounded-xl bg-white/5 p-1">
        {(['ALL', 'SALON', 'CUISINE', 'CHAMBRE', 'GARAGE'] as const).map((z) => {
          const active = z === 'ALL' ? focus === 'ALL' || focus === 'JARDIN' : focus === z;
          return (
            <button
              key={z}
              onClick={() => setFocus(z)}
              className={`rounded-lg py-1 text-[10px] font-bold transition ${active ? 'bg-sky-500 text-white shadow' : 'text-slate-400 hover:bg-white/10 hover:text-white'}`}
            >
              {z === 'ALL' ? 'Tout' : SECTIONS[z].label}
            </button>
          );
        })}
      </div>
      <div className="panel-scroll min-h-0 flex-1 space-y-1.5 overflow-y-auto pr-0.5">
        {zones.map((z) => {
          const { label, Comp } = SECTIONS[z];
          return (
            <React.Fragment key={z}>
              {zones.length > 1 && <RoomHeader>{label}</RoomHeader>}
              <Comp />
            </React.Fragment>
          );
        })}
      </div>
    </div>
  );
};
