import React, { useEffect, useMemo, useRef } from 'react';
import { useFrame } from '@react-three/fiber';
import * as THREE from 'three';
import { useHomeStore } from '../../store/useHomeStore';
import { clampDt, getGlowTexture, getSmokeTexture, useContinuous } from '../../scene/fx';
import { CEILING_Y, DEVICES } from '../../scene/layout';

const PUFFS = 16;
const FLAMES = 4;

/**
 * Détecteur de fumée (mur de la cuisine) + incendie simulé sur la plaque de cuisson :
 * panache de fumée qui monte et s'étale sous le plafond, flammes vacillantes.
 * Tout reste monté : seule la visibilité change (aucune recompilation de shader).
 */
export const SmokeAlarm: React.FC = () => {
  const alert = useHomeStore((s) => s.kitchen.smoke.alert);
  const amp = useRef(0);
  const fireRef = useRef<THREE.Group>(null);
  const puffs = useRef<(THREE.Sprite | null)[]>([]);
  const flames = useRef<(THREE.Mesh | null)[]>([]);

  const seeds = useMemo(() => Array.from({ length: PUFFS }, (_, i) => ({ phase: i / PUFFS, spin: Math.random() * 6, drift: 0.6 + Math.random() * 0.8 })), []);
  const mats = useMemo(() => {
    const smoke = getSmokeTexture();
    return {
      puffs: seeds.map(() => new THREE.SpriteMaterial({ map: smoke, color: '#4b5563', transparent: true, opacity: 0, depthWrite: false })),
      flame: new THREE.MeshBasicMaterial({ color: '#ff8a1f', transparent: true, opacity: 0.9, blending: THREE.AdditiveBlending, depthWrite: false }),
      glow: new THREE.SpriteMaterial({ map: getGlowTexture(), color: '#ff6a1a', transparent: true, opacity: 0, depthWrite: false, blending: THREE.AdditiveBlending }),
      led: new THREE.MeshStandardMaterial({ color: '#16a34a', emissive: '#22c55e', emissiveIntensity: 1.5 }),
    };
  }, [seeds]);
  useEffect(() => () => {
    mats.puffs.forEach((m) => m.dispose());
    mats.flame.dispose();
    mats.glow.dispose();
    mats.led.dispose();
  }, [mats]);

  useEffect(() => {
    mats.led.color.set(alert ? '#dc2626' : '#16a34a');
    mats.led.emissive.set(alert ? '#ef4444' : '#22c55e');
  }, [alert, mats]);

  useContinuous(() => alert || amp.current > 0.01);

  const [sx, sy, sz] = DEVICES.stove;

  useFrame(({ clock }, delta) => {
    amp.current = THREE.MathUtils.damp(amp.current, alert ? 1 : 0, alert ? 1.6 : 2.5, clampDt(delta));
    const a = amp.current;
    const visible = a > 0.01;
    if (fireRef.current) fireRef.current.visible = visible;
    const t = clock.elapsedTime;
    mats.led.emissiveIntensity = alert ? (Math.sin(t * Math.PI * 2 * 1.5) > 0 ? 4 : 0.3) : 1.5;
    if (!visible) return;

    const ceiling = CEILING_Y - 0.25;
    seeds.forEach((seed, i) => {
      const s = puffs.current[i];
      if (!s) return;
      const life = (t * 0.22 + seed.phase) % 1;
      const rise = Math.min(life * 2.4, 1);
      const spread = Math.max(0, life * 2.4 - 1) / 1.4; // étalement sous le plafond
      s.position.set(
        sx - 0.15 - spread * 2.6 * seed.drift + Math.sin(t + seed.spin) * 0.12,
        sy + 0.2 + rise * (ceiling - sy - 0.2),
        sz + Math.sin(seed.spin + life * 4) * (0.25 + spread * 1.4),
      );
      s.scale.setScalar(0.35 + life * 1.9);
      const fade = Math.min(life / 0.12, 1) * (1 - life);
      mats.puffs[i].opacity = a * fade * 0.85;
      mats.puffs[i].rotation = seed.spin + t * 0.2;
    });

    flames.current.forEach((f, i) => {
      if (!f) return;
      const flick = 0.75 + 0.35 * Math.sin(t * (9 + i * 2.3) + i) * Math.sin(t * 5.3 + i * 1.7);
      f.scale.set(a * (0.8 + 0.2 * flick), a * flick, a * (0.8 + 0.2 * flick));
    });
    mats.glow.opacity = a * (0.6 + 0.25 * Math.sin(t * 13));
  });

  return (
    <>
      {/* Détecteur mural */}
      <group position={DEVICES.smokeDetector} rotation-z={Math.PI / 2}>
        <mesh castShadow>
          <cylinderGeometry args={[0.16, 0.18, 0.07, 22]} />
          <meshStandardMaterial color="#f8fafc" roughness={0.35} />
        </mesh>
        <mesh position-y={0.04} material={mats.led}>
          <sphereGeometry args={[0.025, 8, 6]} />
        </mesh>
      </group>

      {/* Incendie simulé */}
      <group ref={fireRef} visible={false}>
        {Array.from({ length: FLAMES }, (_, i) => (
          <mesh
            key={i}
            ref={(m) => { flames.current[i] = m; }}
            position={[sx + (i % 2 ? 0.12 : -0.12), sy + 0.18, sz + (i < 2 ? 0.12 : -0.12)]}
            material={mats.flame}
          >
            <coneGeometry args={[0.1, 0.4, 8]} />
          </mesh>
        ))}
        <sprite position={[sx, sy + 0.3, sz]} scale={[1.6, 1.6, 1]} material={mats.glow} />
        {seeds.map((_, i) => (
          <sprite key={i} ref={(s) => { puffs.current[i] = s; }} material={mats.puffs[i]} />
        ))}
      </group>
    </>
  );
};
