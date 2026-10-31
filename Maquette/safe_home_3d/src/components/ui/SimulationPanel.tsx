import React from 'react';
import { AppWindow, Droplets, Flame, Radar, RotateCcw, Wind } from 'lucide-react';
import type { LucideIcon } from 'lucide-react';
import { useHomeStore } from '../../store/useHomeStore';
import { AIR_QUALITY_LIMIT } from '../../store/useSecurity';

const SimButton: React.FC<{ icon: LucideIcon; label: string; active: boolean; tone: string; onClick: () => void }> = ({ icon: Icon, label, active, tone, onClick }) => (
  <button
    onClick={onClick}
    aria-pressed={active}
    className={`flex items-center gap-2 rounded-xl p-2 text-left text-[11px] font-semibold ring-1 transition active:scale-[0.97] ${
      active ? `${tone} ring-current/40` : 'bg-white/[0.04] text-slate-300 ring-white/5 hover:bg-white/10'
    }`}
  >
    <Icon className="h-4 w-4 shrink-0" />
    <span className="leading-tight">{label}</span>
  </button>
);

/** Mode démo / soutenance : déclenchement direct des capteurs (publiés sur /status vers le backend). */
export const SimulationPanel: React.FC = () => {
  const smoke = useHomeStore((s) => s.kitchen.smoke.alert);
  const leak = useHomeStore((s) => s.kitchen.water.leakDetected);
  const pirSalon = useHomeStore((s) => s.livingRoom.pir.motion);
  const pirChambre = useHomeStore((s) => s.bedroom.pir.motion);
  const pirGarage = useHomeStore((s) => s.garage.pir.motion);
  const windowOpen = useHomeStore((s) => s.bedroom.window.open);
  const air = useHomeStore((s) => s.livingRoom.airQualityPpm);
  const st = useHomeStore.getState;

  return (
    <div className="space-y-2">
      <p className="px-1 text-[10.5px] leading-snug text-slate-400">
        Chaque déclenchement est publié sur le broker : le backend met à jour la base et crée l'alerte correspondante.
      </p>
      <div className="grid grid-cols-2 gap-1.5">
        <SimButton icon={Flame} label="Fumée en cuisine" active={smoke} tone="bg-rose-500/20 text-rose-300" onClick={() => st().setSmoke(!smoke, smoke ? 25 : 560)} />
        <SimButton icon={Droplets} label="Fuite d'eau" active={leak} tone="bg-sky-500/20 text-sky-300" onClick={() => st().setWaterLeak(!leak)} />
        <SimButton icon={Radar} label="Mouvement salon" active={pirSalon} tone="bg-amber-500/20 text-amber-300" onClick={() => st().setMotion('SALON', !pirSalon)} />
        <SimButton icon={Radar} label="Mouvement chambre" active={pirChambre} tone="bg-amber-500/20 text-amber-300" onClick={() => st().setMotion('CHAMBRE', !pirChambre)} />
        <SimButton icon={Radar} label="Mouvement garage" active={pirGarage} tone="bg-amber-500/20 text-amber-300" onClick={() => st().setMotion('GARAGE', !pirGarage)} />
        <SimButton icon={AppWindow} label="Fenêtre chambre" active={windowOpen} tone="bg-amber-500/20 text-amber-300" onClick={() => st().setWindow(!windowOpen)} />
        <SimButton
          icon={Wind}
          label="Air dégradé (CO₂)"
          active={air > AIR_QUALITY_LIMIT}
          tone="bg-lime-500/20 text-lime-300"
          onClick={() => st().setAirQuality(air > AIR_QUALITY_LIMIT ? 420 : 1450)}
        />
        <button
          onClick={() => st().resetAlerts()}
          className="flex items-center justify-center gap-1.5 rounded-xl bg-white/8 p-2 text-[11px] font-bold text-slate-200 ring-1 ring-white/10 transition hover:bg-white/14"
        >
          <RotateCcw className="h-3.5 w-3.5 text-sky-300" />
          Tout réinitialiser
        </button>
      </div>
    </div>
  );
};
