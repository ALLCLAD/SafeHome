import { useMemo } from 'react';
import { useShallow } from 'zustand/react/shallow';
import { useHomeStore } from './useHomeStore';
import type { ActiveAlert, SecurityLevel } from '../types/home.types';

export interface SecuritySummary {
  level: SecurityLevel;
  alarm: boolean;
  alerts: ActiveAlert[];
}

export const AIR_QUALITY_LIMIT = 1000;

/**
 * Badge de sécurité global (cahier des charges, Écran 2) :
 *  - Critique  : fumée, fuite d'eau, intrusion (mouvement avec surveillance armée), sirène
 *  - Attention : fenêtre de chambre ouverte, qualité d'air dégradée, mouvement simple
 */
export const useSecurity = (): SecuritySummary => {
  const s = useHomeStore(
    useShallow((st) => ({
      smoke: st.kitchen.smoke.alert,
      ppm: st.kitchen.smoke.ppm,
      leak: st.kitchen.water.leakDetected,
      armed: st.security.armed,
      alarm: st.security.alarm,
      pirSalon: st.livingRoom.pir.motion,
      pirChambre: st.bedroom.pir.motion,
      pirGarage: st.garage.pir.motion,
      window: st.bedroom.window.open,
      air: st.livingRoom.airQualityPpm,
    })),
  );

  return useMemo(() => {
    const alerts: ActiveAlert[] = [];
    if (s.smoke) alerts.push({ zone: 'CUISINE', kind: 'FIRE', severity: 'CRITICAL', message: `Incendie en cuisine (${s.ppm} PPM)` });
    if (s.leak) alerts.push({ zone: 'CUISINE', kind: 'WATER', severity: 'CRITICAL', message: "Fuite d'eau en cuisine" });
    const pirs = [
      ['SALON', s.pirSalon, 'au salon'],
      ['CHAMBRE', s.pirChambre, 'dans la chambre'],
      ['GARAGE', s.pirGarage, 'dans le garage'],
    ] as const;
    for (const [zone, motion, where] of pirs) {
      if (!motion) continue;
      alerts.push(
        s.armed
          ? { zone, kind: 'INTRUSION', severity: 'CRITICAL', message: `Intrusion ${where}` }
          : { zone, kind: 'MOTION', severity: 'WARNING', message: `Mouvement ${where}` },
      );
    }
    if (s.window) alerts.push({ zone: 'CHAMBRE', kind: 'WINDOW', severity: 'WARNING', message: 'Fenêtre de la chambre ouverte' });
    if (s.air > AIR_QUALITY_LIMIT) alerts.push({ zone: 'SALON', kind: 'AIR', severity: 'WARNING', message: `Air dégradé au salon (${s.air} PPM)` });

    const level: SecurityLevel =
      s.alarm || alerts.some((a) => a.severity === 'CRITICAL') ? 'CRITICAL' : alerts.length ? 'WARNING' : 'SECURE';
    return { level, alarm: s.alarm, alerts };
  }, [s]);
};
