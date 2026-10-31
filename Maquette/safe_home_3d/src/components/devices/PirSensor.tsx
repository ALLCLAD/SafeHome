import React, { useEffect, useMemo, useRef } from 'react';
import { useFrame } from '@react-three/fiber';
import * as THREE from 'three';
import { clampDt, useContinuous } from '../../scene/fx';
import type { Vec3 } from '../../scene/layout';

interface PirSensorProps {
  position: Vec3;
  yaw: number; // orientation vers l'intérieur de la pièce
  motion: boolean;
  armed: boolean;
}

const RANGE = 4.2;
const PITCH = 0.62; // inclinaison vers le sol

/**
 * Détecteur de mouvement : cône de détection visible.
 * Discret quand la surveillance est armée, balayage pulsé (ambre / rouge si intrusion) en cas de mouvement.
 */
export const PirSensor: React.FC<PirSensorProps> = ({ position, yaw, motion, armed }) => {
  const coneRef = useRef<THREE.Group>(null);
  const amp = useRef(0);

  const cone = useMemo(() => {
    const g = new THREE.ConeGeometry(2.1, RANGE, 28, 1, true);
    g.translate(0, -RANGE / 2, 0); // sommet du cône sur le capteur
    return g;
  }, []);
  const mats = useMemo(
    () => ({
      beam: new THREE.MeshBasicMaterial({ transparent: true, opacity: 0, depthWrite: false, side: THREE.DoubleSide, blending: THREE.AdditiveBlending }),
      lens: new THREE.MeshStandardMaterial({ color: '#0f172a', emissive: '#0ea5e9', emissiveIntensity: 0.6 }),
    }),
    [],
  );
  useEffect(() => () => {
    cone.dispose();
    mats.beam.dispose();
    mats.lens.dispose();
  }, [cone, mats]);

  const target = motion ? 1 : armed ? 0.25 : 0;
  const color = motion ? (armed ? '#ff1f4b' : '#ffb020') : '#38bdf8';
  useEffect(() => {
    mats.beam.color.set(color);
    mats.lens.emissive.set(motion ? color : '#0ea5e9');
  }, [color, motion, mats]);

  useContinuous(() => motion || Math.abs(amp.current - target) > 0.005);

  useFrame(({ clock }, delta) => {
    amp.current = THREE.MathUtils.damp(amp.current, target, 5, clampDt(delta));
    const g = coneRef.current;
    if (!g) return;
    g.visible = amp.current > 0.01;
    const t = clock.elapsedTime;
    const p = motion ? 0.55 + 0.45 * Math.sin(t * Math.PI * 2 * 1.2) : 1;
    mats.beam.opacity = amp.current * 0.22 * p;
    mats.lens.emissiveIntensity = motion ? 1 + 3 * p : 0.6;
    // Balayage gauche / droite pendant la détection
    g.rotation.y = motion ? Math.sin(t * 1.6) * 0.3 : g.rotation.y * 0.9;
  });

  return (
    <group position={position} rotation-y={yaw}>
      <mesh castShadow>
        <boxGeometry args={[0.16, 0.2, 0.12]} />
        <meshStandardMaterial color="#f8fafc" />
      </mesh>
      <mesh position-z={0.065} material={mats.lens}>
        <sphereGeometry args={[0.055, 14, 10]} />
      </mesh>
      <group ref={coneRef} visible={false}>
        <mesh geometry={cone} material={mats.beam} rotation-x={-(Math.PI / 2 - PITCH)} />
      </group>
    </group>
  );
};
