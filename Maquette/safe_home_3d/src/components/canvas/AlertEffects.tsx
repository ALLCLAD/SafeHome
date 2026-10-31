import React, { useEffect, useMemo, useRef } from 'react';
import { useFrame } from '@react-three/fiber';
import * as THREE from 'three';
import { useSecurity } from '../../store/useSecurity';
import { clampDt, getGlowTexture, useContinuous } from '../../scene/fx';
import { CEILING_Y, DEVICES, FLOOR_Y, ROOMS, WALL_H, roomCenter, roomSize } from '../../scene/layout';
import type { ActiveAlert, AlertKind, RoomZone } from '../../types/home.types';

const ALERT_COLORS: Record<AlertKind, string> = {
  FIRE: '#ff4a1c',
  WATER: '#2f8cff',
  INTRUSION: '#ff1f4b',
  MOTION: '#ffb020',
  WINDOW: '#ffb020',
  AIR: '#a3e635',
};

const PRIORITY: Record<AlertKind, number> = { FIRE: 6, INTRUSION: 5, WATER: 4, MOTION: 3, WINDOW: 2, AIR: 1 };

const topAlertByZone = (alerts: ActiveAlert[]) => {
  const out: Partial<Record<RoomZone, ActiveAlert>> = {};
  for (const a of alerts) {
    const cur = out[a.zone];
    if (!cur || PRIORITY[a.kind] > PRIORITY[cur.kind]) out[a.zone] = a;
  }
  return out;
};

// Pulsation douce (sinus) : lisible sans effet stroboscopique agressif
const pulse = (t: number, hz: number) => 0.5 + 0.5 * Math.sin(t * Math.PI * 2 * hz);

/** Clignotement de la pièce concernée : sol teinté + contour lumineux des murs. */
const RoomAlertZone: React.FC<{ zone: RoomZone; alert?: ActiveAlert }> = ({ zone, alert }) => {
  const [cx, cz] = roomCenter(ROOMS[zone]);
  const [w, d] = roomSize(ROOMS[zone]);
  const amp = useRef(0);
  const color = useRef(new THREE.Color('#ff0000'));
  const floorRef = useRef<THREE.Mesh>(null);
  const edgesRef = useRef<THREE.LineSegments>(null);

  const edges = useMemo(() => new THREE.EdgesGeometry(new THREE.BoxGeometry(w - 0.25, WALL_H, d - 0.25)), [w, d]);
  const mats = useMemo(
    () => ({
      floor: new THREE.MeshBasicMaterial({ transparent: true, opacity: 0, depthWrite: false, blending: THREE.AdditiveBlending }),
      edges: new THREE.LineBasicMaterial({ transparent: true, opacity: 0, depthWrite: false }),
    }),
    [],
  );
  useEffect(() => () => {
    edges.dispose();
    mats.floor.dispose();
    mats.edges.dispose();
  }, [edges, mats]);

  useEffect(() => {
    if (alert) color.current.set(ALERT_COLORS[alert.kind]);
  }, [alert]);

  const active = !!alert;
  useContinuous(() => active || amp.current > 0.01);

  useFrame(({ clock }, delta) => {
    amp.current = THREE.MathUtils.damp(amp.current, active ? 1 : 0, 6, clampDt(delta));
    const visible = amp.current > 0.01;
    if (floorRef.current) floorRef.current.visible = visible;
    if (edgesRef.current) edgesRef.current.visible = visible;
    if (!visible) return;
    const critical = alert?.severity === 'CRITICAL';
    const p = pulse(clock.elapsedTime, critical ? 1.4 : 0.7);
    mats.floor.color.copy(color.current);
    mats.edges.color.copy(color.current);
    mats.floor.opacity = amp.current * (critical ? 0.18 + 0.3 * p : 0.1 + 0.16 * p);
    mats.edges.opacity = amp.current * (0.35 + 0.65 * p);
  });

  return (
    <group position={[cx, 0, cz]}>
      <mesh ref={floorRef} rotation-x={-Math.PI / 2} position-y={FLOOR_Y + 0.02} material={mats.floor} visible={false}>
        <planeGeometry args={[w - 0.25, d - 0.25]} />
      </mesh>
      <lineSegments ref={edgesRef} geometry={edges} material={mats.edges} position-y={FLOOR_Y + WALL_H / 2} visible={false} />
    </group>
  );
};

/**
 * Une seule lumière d'alerte, toujours montée (intensité 0 au repos) : ajouter/retirer
 * des lumières forcerait la recompilation de tous les shaders et provoquerait un gel.
 */
const AlertLight: React.FC<{ alert?: ActiveAlert; alarm: boolean }> = ({ alert, alarm }) => {
  const ref = useRef<THREE.PointLight>(null);
  const amp = useRef(0);
  const target = useMemo(() => new THREE.Vector3(), []);
  const color = useMemo(() => new THREE.Color(), []);

  const active = !!alert || alarm;
  useContinuous(() => active || amp.current > 0.01);

  useFrame(({ clock }, delta) => {
    const l = ref.current;
    if (!l) return;
    const dt = clampDt(delta);
    amp.current = THREE.MathUtils.damp(amp.current, active ? 1 : 0, 5, dt);
    if (alert) {
      const [x, z] = roomCenter(ROOMS[alert.zone]);
      target.set(x, CEILING_Y - 0.4, z);
      color.set(ALERT_COLORS[alert.kind]);
    } else if (alarm) {
      target.set(-0.5, CEILING_Y + 1.5, 0);
      color.set('#ff1f3d');
    }
    l.position.lerp(target, 1 - Math.exp(-8 * dt));
    l.color.lerp(color, 1 - Math.exp(-8 * dt));
    l.intensity = amp.current * (4 + 15 * pulse(clock.elapsedTime, 1.4));
  });

  return <pointLight ref={ref} intensity={0} distance={11} decay={1.6} />;
};

/** Sirène virtuelle : gyrophares tournants + onde rouge au sol autour de la maison. */
const AlarmBeacons: React.FC<{ active: boolean }> = ({ active }) => {
  const amp = useRef(0);
  const groupRef = useRef<THREE.Group>(null);
  const spinners = useRef<(THREE.Group | null)[]>([]);
  const ringRef = useRef<THREE.Mesh>(null);

  const mats = useMemo(() => {
    const glow = getGlowTexture();
    return {
      dome: new THREE.MeshStandardMaterial({ color: '#7f1d1d', emissive: '#ff1f3d', emissiveIntensity: 0, transparent: true, opacity: 0.9 }),
      beam: new THREE.MeshBasicMaterial({ map: glow, color: '#ff2a3d', transparent: true, opacity: 0, depthWrite: false, side: THREE.DoubleSide, blending: THREE.AdditiveBlending }),
      ring: new THREE.MeshBasicMaterial({ color: '#ff2a3d', transparent: true, opacity: 0, depthWrite: false, blending: THREE.AdditiveBlending }),
    };
  }, []);
  useEffect(() => () => Object.values(mats).forEach((m) => m.dispose()), [mats]);

  useContinuous(() => active || amp.current > 0.01);

  useFrame(({ clock }, delta) => {
    const dt = clampDt(delta);
    amp.current = THREE.MathUtils.damp(amp.current, active ? 1 : 0, 5, dt);
    const visible = amp.current > 0.01;
    if (groupRef.current) groupRef.current.visible = visible;
    if (!visible) return;
    const t = clock.elapsedTime;
    spinners.current.forEach((s) => s && (s.rotation.y += dt * 6));
    mats.dome.emissiveIntensity = amp.current * (1.5 + 2.5 * pulse(t, 1.5));
    mats.beam.opacity = amp.current * 0.55;
    // Onde qui s'élargit puis s'efface, en boucle toutes les 1.6 s
    const wave = (t / 1.6) % 1;
    if (ringRef.current) ringRef.current.scale.setScalar(0.85 + wave * 0.5);
    mats.ring.opacity = amp.current * 0.5 * (1 - wave);
  });

  return (
    <group ref={groupRef} visible={false}>
      {DEVICES.beacons.map((p, i) => (
        <group key={i} position={p}>
          <mesh>
            <cylinderGeometry args={[0.16, 0.18, 0.08, 14]} />
            <meshStandardMaterial color="#1f2937" />
          </mesh>
          <mesh position-y={0.14} material={mats.dome}>
            <sphereGeometry args={[0.15, 14, 10, 0, Math.PI * 2, 0, Math.PI / 2]} />
          </mesh>
          <group ref={(g) => { spinners.current[i] = g; }} position-y={0.14}>
            <mesh position-x={1.6} rotation-z={Math.PI / 2} material={mats.beam}>
              <planeGeometry args={[0.7, 3.2]} />
            </mesh>
            <mesh position-x={-1.6} rotation-z={Math.PI / 2} material={mats.beam}>
              <planeGeometry args={[0.7, 3.2]} />
            </mesh>
          </group>
        </group>
      ))}
      <mesh ref={ringRef} rotation-x={-Math.PI / 2} position={[-0.5, 0.04, 0]} material={mats.ring}>
        <ringGeometry args={[9.2, 9.8, 64]} />
      </mesh>
    </group>
  );
};

export const AlertEffects: React.FC = () => {
  const { alerts, alarm } = useSecurity();
  const byZone = useMemo(() => topAlertByZone(alerts), [alerts]);
  const top = useMemo(
    () => alerts.reduce<ActiveAlert | undefined>((best, a) => (!best || PRIORITY[a.kind] > PRIORITY[best.kind] ? a : best), undefined),
    [alerts],
  );

  return (
    <>
      {(Object.keys(ROOMS) as RoomZone[]).map((z) => (
        <RoomAlertZone key={z} zone={z} alert={byZone[z]} />
      ))}
      <AlertLight alert={top} alarm={alarm} />
      <AlarmBeacons active={alarm} />
    </>
  );
};
