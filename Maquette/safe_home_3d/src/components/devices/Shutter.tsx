import React, { useMemo, useRef } from 'react';
import * as THREE from 'three';
import { useHomeStore } from '../../store/useHomeStore';
import { getGlassMaterial, useDamped } from '../../scene/fx';
import { FLOOR_Y, SHUTTER_WINDOW } from '../../scene/layout';

const X0 = SHUTTER_WINDOW.a;
const X1 = SHUTTER_WINDOW.b;
const WIDTH = X1 - X0;
const BOTTOM = FLOOR_Y + SHUTTER_WINDOW.y0;
const TOP = FLOOR_Y + SHUTTER_WINDOW.y1;
const HEIGHT = TOP - BOTTOM;
const SLAT_H = 0.15;
const SLATS = Math.ceil(HEIGHT / (SLAT_H - 0.005)) + 1;
const OUTSIDE_Z = -6.17;
const SASH_ANGLE = 1.1;

/**
 * Volet roulant motorisé (extérieur) + fenêtre ouvrante à deux battants (intérieur).
 * Les lames sont un InstancedMesh : 1 appel de dessin, matrices recalculées seulement en mouvement.
 */
export const Shutter: React.FC = () => {
  const position = useHomeStore((s) => s.bedroom.shutter.position);
  const windowOpen = useHomeStore((s) => s.bedroom.window.open);

  const slatsRef = useRef<THREE.InstancedMesh>(null);
  const leftSash = useRef<THREE.Group>(null);
  const rightSash = useRef<THREE.Group>(null);
  const last = useRef(-1);
  const tmp = useMemo(() => new THREE.Object3D(), []);

  const layout = (open: number) => {
    const mesh = slatsRef.current;
    if (!mesh || Math.abs(open - last.current) < 1e-4) return;
    last.current = open;
    const offset = open * HEIGHT;
    for (let i = 0; i < SLATS; i++) {
      const y = BOTTOM + SLAT_H / 2 + i * (SLAT_H - 0.005) + offset;
      tmp.position.set((X0 + X1) / 2, y, OUTSIDE_Z);
      // Une lame remontée dans le caisson disparaît
      tmp.scale.setScalar(y < TOP - SLAT_H * 0.3 ? 1 : 0);
      tmp.updateMatrix();
      mesh.setMatrixAt(i, tmp.matrix);
    }
    mesh.instanceMatrix.needsUpdate = true;
  };

  useDamped(position / 100, 2.6, (v) => layout(v));
  useDamped(windowOpen ? 1 : 0, 4, (v) => {
    if (leftSash.current) leftSash.current.rotation.y = -v * SASH_ANGLE;
    if (rightSash.current) rightSash.current.rotation.y = v * SASH_ANGLE;
  });

  const glass = getGlassMaterial('CHAMBRE');
  const half = WIDTH / 2;
  const sensor = windowOpen ? '#f97316' : '#22c55e';

  return (
    <group>
      {/* Caisson + coulisses */}
      <mesh position={[(X0 + X1) / 2, TOP + 0.17, OUTSIDE_Z - 0.03]} castShadow>
        <boxGeometry args={[WIDTH + 0.3, 0.34, 0.3]} />
        <meshStandardMaterial color="#475569" metalness={0.4} roughness={0.5} />
      </mesh>
      {[X0 - 0.05, X1 + 0.05].map((x) => (
        <mesh key={x} position={[x, (BOTTOM + TOP) / 2, OUTSIDE_Z]}>
          <boxGeometry args={[0.07, HEIGHT + 0.05, 0.09]} />
          <meshStandardMaterial color="#334155" />
        </mesh>
      ))}
      <instancedMesh ref={slatsRef} args={[undefined, undefined, SLATS]} castShadow>
        <boxGeometry args={[WIDTH, SLAT_H - 0.02, 0.04]} />
        <meshStandardMaterial color="#94a3b8" metalness={0.45} roughness={0.45} />
      </instancedMesh>

      {/* Fenêtre à deux battants s'ouvrant vers l'intérieur */}
      {[
        { ref: leftSash, hinge: X0, dir: 1 },
        { ref: rightSash, hinge: X1, dir: -1 },
      ].map(({ ref, hinge, dir }) => (
        <group key={hinge} ref={ref} position={[hinge, BOTTOM, -6]}>
          <mesh position={[(dir * half) / 2, HEIGHT / 2, 0]} material={glass}>
            <boxGeometry args={[half - 0.08, HEIGHT - 0.08, 0.03]} />
          </mesh>
          {/* Cadre */}
          <mesh position={[(dir * half) / 2, HEIGHT - 0.03, 0]}>
            <boxGeometry args={[half, 0.06, 0.06]} />
            <meshStandardMaterial color="#f1f5f9" />
          </mesh>
          <mesh position={[(dir * half) / 2, 0.03, 0]}>
            <boxGeometry args={[half, 0.06, 0.06]} />
            <meshStandardMaterial color="#f1f5f9" />
          </mesh>
          <mesh position={[dir * (half - 0.03), HEIGHT / 2, 0]}>
            <boxGeometry args={[0.06, HEIGHT, 0.06]} />
            <meshStandardMaterial color="#f1f5f9" />
          </mesh>
        </group>
      ))}

      {/* Capteur d'ouverture */}
      <mesh position={[(X0 + X1) / 2 + 0.12, TOP - 0.1, -5.86]}>
        <boxGeometry args={[0.08, 0.16, 0.05]} />
        <meshStandardMaterial color={sensor} emissive={sensor} emissiveIntensity={2} />
      </mesh>
    </group>
  );
};
