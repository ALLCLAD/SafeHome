import React from 'react';
import { useHomeStore } from '../../store/useHomeStore';
import { DEVICES } from '../../scene/layout';

/** Thermostat mural : l'anneau indique chauffe (orange), refroidissement (bleu) ou consigne atteinte (vert). */
export const Thermostat3D: React.FC = () => {
  const t = useHomeStore((s) => s.livingRoom.thermostat);
  const diff = t.targetTemp - t.currentTemp;
  const ring = diff > 0.2 ? '#f97316' : diff < -0.2 ? '#38bdf8' : '#22c55e';

  return (
    <group position={DEVICES.thermostat}>
      <mesh rotation-x={Math.PI / 2} castShadow>
        <cylinderGeometry args={[0.17, 0.17, 0.05, 28]} />
        <meshStandardMaterial color="#111827" metalness={0.7} roughness={0.25} />
      </mesh>
      <mesh position-z={0.027}>
        <ringGeometry args={[0.13, 0.16, 28]} />
        <meshStandardMaterial color={ring} emissive={ring} emissiveIntensity={2.2} />
      </mesh>
    </group>
  );
};
