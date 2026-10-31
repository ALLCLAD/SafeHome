import React, { useRef } from 'react';
import * as THREE from 'three';
import { useHomeStore } from '../../store/useHomeStore';
import { useDamped } from '../../scene/fx';
import { FLOOR_Y, FRONT_DOOR } from '../../scene/layout';

const WIDTH = FRONT_DOOR.b - FRONT_DOOR.a;
const HEIGHT = FRONT_DOOR.y1;
const OPEN_ANGLE = 1.35; // ouverture vers l'intérieur

/** Porte d'entrée connectée : vantail pivotant + pêne qui sort quand la serrure est verrouillée. */
export const FrontDoor: React.FC = () => {
  const door = useHomeStore((s) => s.livingRoom.door);
  const leafRef = useRef<THREE.Group>(null);
  const boltRef = useRef<THREE.Mesh>(null);

  useDamped(door.open ? 1 : 0, 4.5, (v) => {
    if (leafRef.current) leafRef.current.rotation.y = v * OPEN_ANGLE;
  });
  useDamped(door.locked ? 1 : 0, 12, (v) => {
    if (boltRef.current) boltRef.current.position.x = WIDTH - 0.04 + v * 0.07;
  });

  const led = door.locked ? '#ef4444' : '#22c55e';

  return (
    <group position={[FRONT_DOOR.a, FLOOR_Y, 6]}>
      {/* Dormant */}
      <mesh position={[-0.04, HEIGHT / 2, 0]}>
        <boxGeometry args={[0.08, HEIGHT + 0.05, 0.24]} />
        <meshStandardMaterial color="#334155" />
      </mesh>
      <mesh position={[WIDTH + 0.04, HEIGHT / 2, 0]}>
        <boxGeometry args={[0.08, HEIGHT + 0.05, 0.24]} />
        <meshStandardMaterial color="#334155" />
      </mesh>
      <mesh position={[WIDTH / 2, HEIGHT + 0.03, 0]}>
        <boxGeometry args={[WIDTH + 0.16, 0.08, 0.24]} />
        <meshStandardMaterial color="#334155" />
      </mesh>

      {/* Vantail articulé à gauche */}
      <group ref={leafRef}>
        <mesh position={[WIDTH / 2, HEIGHT / 2, 0]} castShadow>
          <boxGeometry args={[WIDTH - 0.02, HEIGHT - 0.02, 0.06]} />
          <meshStandardMaterial color="#7c2d12" roughness={0.55} />
        </mesh>
        {/* Panneaux décoratifs */}
        <mesh position={[WIDTH / 2, HEIGHT * 0.7, 0.035]}>
          <boxGeometry args={[WIDTH * 0.65, HEIGHT * 0.32, 0.01]} />
          <meshStandardMaterial color="#9a3412" roughness={0.5} />
        </mesh>
        <mesh position={[WIDTH / 2, HEIGHT * 0.28, 0.035]}>
          <boxGeometry args={[WIDTH * 0.65, HEIGHT * 0.32, 0.01]} />
          <meshStandardMaterial color="#9a3412" roughness={0.5} />
        </mesh>
        {/* Poignée + serrure connectée */}
        <mesh position={[WIDTH - 0.14, 1.0, 0.06]}>
          <boxGeometry args={[0.16, 0.04, 0.04]} />
          <meshStandardMaterial color="#d4d4d8" metalness={0.9} roughness={0.25} />
        </mesh>
        <mesh position={[WIDTH - 0.14, 1.15, 0.045]}>
          <boxGeometry args={[0.07, 0.16, 0.02]} />
          <meshStandardMaterial color="#111827" />
        </mesh>
        <mesh position={[WIDTH - 0.14, 1.19, 0.058]}>
          <sphereGeometry args={[0.018, 8, 6]} />
          <meshStandardMaterial color={led} emissive={led} emissiveIntensity={3} />
        </mesh>
        <mesh ref={boltRef} position={[WIDTH - 0.04, 1.0, 0]}>
          <boxGeometry args={[0.08, 0.05, 0.03]} />
          <meshStandardMaterial color="#a1a1aa" metalness={0.9} roughness={0.2} />
        </mesh>
      </group>
    </group>
  );
};
