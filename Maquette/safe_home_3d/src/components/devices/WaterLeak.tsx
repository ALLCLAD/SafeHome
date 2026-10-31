import React, { useEffect, useMemo, useRef } from 'react';
import { useFrame } from '@react-three/fiber';
import * as THREE from 'three';
import { useHomeStore } from '../../store/useHomeStore';
import { clampDt, useContinuous } from '../../scene/fx';
import { DEVICES, FLOOR_Y } from '../../scene/layout';

const RIPPLES = 3;
const DROPS = 4;

/** Capteur de fuite : flaque qui s'étend, ondes concentriques et gouttes qui tombent du meuble d'évier. */
export const WaterLeak: React.FC = () => {
  const leak = useHomeStore((s) => s.kitchen.water.leakDetected);
  const amp = useRef(0);
  const groupRef = useRef<THREE.Group>(null);
  const puddleRef = useRef<THREE.Mesh>(null);
  const ripples = useRef<(THREE.Mesh | null)[]>([]);
  const drops = useRef<(THREE.Mesh | null)[]>([]);

  const mats = useMemo(
    () => ({
      puddle: new THREE.MeshStandardMaterial({ color: '#2563eb', transparent: true, opacity: 0.6, roughness: 0.05, metalness: 0.3, depthWrite: false }),
      ripples: Array.from({ length: RIPPLES }, () => new THREE.MeshBasicMaterial({ color: '#93c5fd', transparent: true, opacity: 0, depthWrite: false, blending: THREE.AdditiveBlending })),
      drop: new THREE.MeshStandardMaterial({ color: '#60a5fa', transparent: true, opacity: 0.85, roughness: 0.05 }),
    }),
    [],
  );
  useEffect(() => () => {
    mats.puddle.dispose();
    mats.ripples.forEach((m) => m.dispose());
    mats.drop.dispose();
  }, [mats]);

  useContinuous(() => leak || amp.current > 0.01);

  const [wx, , wz] = DEVICES.waterSensor;

  useFrame(({ clock }, delta) => {
    amp.current = THREE.MathUtils.damp(amp.current, leak ? 1 : 0, leak ? 0.9 : 2, clampDt(delta));
    const a = amp.current;
    const visible = a > 0.01;
    if (groupRef.current) groupRef.current.visible = visible;
    if (!visible) return;
    const t = clock.elapsedTime;
    if (puddleRef.current) puddleRef.current.scale.set(a * 1.3, a, 1);
    ripples.current.forEach((r, i) => {
      if (!r) return;
      const life = (t * 0.6 + i / RIPPLES) % 1;
      r.scale.setScalar(0.15 + life * a * 1.1);
      mats.ripples[i].opacity = a * 0.6 * (1 - life);
    });
    drops.current.forEach((d, i) => {
      if (!d) return;
      const life = (t * 1.4 + i / DROPS) % 1;
      d.position.y = FLOOR_Y + 0.85 - life * life * 0.85;
      d.visible = leak;
    });
  });

  const led = leak ? '#3b82f6' : '#22c55e';

  return (
    <group position={[wx, 0, wz]}>
      {/* Sonde au sol */}
      <mesh position-y={FLOOR_Y + 0.03}>
        <cylinderGeometry args={[0.1, 0.11, 0.05, 16]} />
        <meshStandardMaterial color="#e2e8f0" />
      </mesh>
      <mesh position-y={FLOOR_Y + 0.06}>
        <sphereGeometry args={[0.022, 8, 6]} />
        <meshStandardMaterial color={led} emissive={led} emissiveIntensity={2.5} />
      </mesh>

      <group ref={groupRef} visible={false}>
        <mesh ref={puddleRef} rotation-x={-Math.PI / 2} position-y={FLOOR_Y + 0.006} material={mats.puddle}>
          <circleGeometry args={[0.9, 36]} />
        </mesh>
        {mats.ripples.map((m, i) => (
          <mesh key={i} ref={(r) => { ripples.current[i] = r; }} rotation-x={-Math.PI / 2} position-y={FLOOR_Y + 0.012} material={m}>
            <ringGeometry args={[0.85, 0.92, 40]} />
          </mesh>
        ))}
        {Array.from({ length: DROPS }, (_, i) => (
          <mesh key={i} ref={(d) => { drops.current[i] = d; }} position={[0.12, FLOOR_Y + 0.8, (i - 1.5) * 0.12]} material={mats.drop}>
            <sphereGeometry args={[0.03, 8, 6]} />
          </mesh>
        ))}
      </group>
    </group>
  );
};
