import React, { useRef } from 'react';
import * as THREE from 'three';
import { useHomeStore } from '../../store/useHomeStore';
import { useDamped } from '../../scene/fx';
import { FLOOR_Y, GARAGE_DOOR } from '../../scene/layout';

const WIDTH = GARAGE_DOOR.b - GARAGE_DOOR.a;
const HEIGHT = GARAGE_DOOR.y1;
const CENTER_Z = (GARAGE_DOOR.a + GARAGE_DOOR.b) / 2;
const RIBS = 7;

/** Porte de garage enroulable : le tablier remonte dans le caisson, gyrophare orange pendant le mouvement. */
export const GarageDoor: React.FC = () => {
  const door = useHomeStore((s) => s.garage.door);
  const curtainRef = useRef<THREE.Group>(null);
  const warnMat = useRef<THREE.MeshStandardMaterial>(null);
  const target = door.open ? 1 : 0;

  useDamped(target, 2.2, (v) => {
    if (curtainRef.current) {
      const s = 1 - v * 0.94;
      curtainRef.current.scale.y = s;
      curtainRef.current.visible = s > 0.07;
    }
    // Feu orange clignotant tant que la porte bouge (sécurité)
    if (warnMat.current) {
      const moving = Math.abs(target - v) > 0.01;
      warnMat.current.emissiveIntensity = moving ? (Math.floor(performance.now() / 250) % 2 ? 3 : 0.2) : 0;
    }
  });

  const led = door.locked ? '#ef4444' : '#22c55e';

  return (
    <group position={[6, FLOOR_Y, CENTER_Z]}>
      {/* Caisson d'enroulement */}
      <mesh position={[0.2, HEIGHT + 0.2, 0]} castShadow>
        <boxGeometry args={[0.3, 0.32, WIDTH + 0.2]} />
        <meshStandardMaterial color="#4b5563" metalness={0.5} roughness={0.45} />
      </mesh>
      {/* Coulisses */}
      {[-1, 1].map((side) => (
        <mesh key={side} position={[0.13, HEIGHT / 2, side * (WIDTH / 2 + 0.03)]}>
          <boxGeometry args={[0.08, HEIGHT, 0.08]} />
          <meshStandardMaterial color="#374151" />
        </mesh>
      ))}

      {/* Tablier : pivot en haut pour qu'il s'enroule vers le caisson */}
      <group position-y={HEIGHT} ref={curtainRef}>
        <mesh position={[0.12, -HEIGHT / 2, 0]} castShadow>
          <boxGeometry args={[0.05, HEIGHT, WIDTH]} />
          <meshStandardMaterial color="#d6d9de" metalness={0.35} roughness={0.5} />
        </mesh>
        {Array.from({ length: RIBS }, (_, i) => (
          <mesh key={i} position={[0.155, -((i + 0.5) * HEIGHT) / RIBS, 0]}>
            <boxGeometry args={[0.02, 0.035, WIDTH - 0.05]} />
            <meshStandardMaterial color="#9ca3af" />
          </mesh>
        ))}
      </group>

      {/* Feu de manœuvre + voyant de verrouillage */}
      <mesh position={[0.25, HEIGHT + 0.42, WIDTH / 2 + 0.05]}>
        <sphereGeometry args={[0.08, 10, 8]} />
        <meshStandardMaterial ref={warnMat} color="#b45309" emissive="#f59e0b" emissiveIntensity={0} />
      </mesh>
      <mesh position={[0.17, 1.2, -WIDTH / 2 - 0.18]}>
        <boxGeometry args={[0.04, 0.14, 0.09]} />
        <meshStandardMaterial color={led} emissive={led} emissiveIntensity={2.5} />
      </mesh>
    </group>
  );
};
