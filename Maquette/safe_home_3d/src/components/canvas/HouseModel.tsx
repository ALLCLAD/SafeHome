import React, { useEffect, useMemo } from 'react';
import { buildHouseGeometry } from '../../scene/houseModel';
import { DEVICES, FLOOR_Y, OPENINGS, SHUTTER_WINDOW, type Opening, type Vec3 } from '../../scene/layout';
import { getGlassMaterial } from '../../scene/fx';
import type { RoomZone } from '../../types/home.types';

interface GlassPane {
  zone: RoomZone;
  pos: Vec3;
  size: Vec3;
}

// Vitres fixes (la fenêtre de la chambre, ouvrante, est gérée par <Shutter/>)
const panes = (): GlassPane[] => {
  const out: GlassPane[] = [];
  const add = (list: Opening[], axis: 'x' | 'z', fixed: number) => {
    for (const o of list) {
      if (!o.glass || o === SHUTTER_WINDOW) continue;
      const y = FLOOR_Y + (o.y0 + o.y1) / 2;
      const h = o.y1 - o.y0;
      const mid = (o.a + o.b) / 2;
      const w = o.b - o.a;
      out.push(
        axis === 'x'
          ? { zone: o.glass, pos: [mid, y, fixed], size: [w, h, 0.04] }
          : { zone: o.glass, pos: [fixed, y, mid], size: [0.04, h, w] },
      );
    }
  };
  add(OPENINGS.front, 'x', 6);
  add(OPENINGS.back, 'x', -6);
  add(OPENINGS.left, 'z', -7);
  add(OPENINGS.right, 'z', 6);
  return out;
};

export const HouseModel: React.FC = () => {
  const geometry = useMemo(() => buildHouseGeometry(DEVICES.gardenLamps), []);
  const glass = useMemo(panes, []);
  useEffect(() => () => geometry.dispose(), [geometry]);

  return (
    <>
      {/* Décor fixe fusionné : 1 seul appel de dessin */}
      <mesh geometry={geometry} castShadow receiveShadow>
        <meshStandardMaterial vertexColors roughness={0.85} metalness={0.02} />
      </mesh>

      {/* Terrain */}
      <mesh rotation-x={-Math.PI / 2} position-y={-0.002} receiveShadow>
        <planeGeometry args={[160, 160]} />
        <meshStandardMaterial color="#6d9b4b" roughness={1} />
      </mesh>

      {glass.map((g, i) => (
        <mesh key={i} position={g.pos} material={getGlassMaterial(g.zone)}>
          <boxGeometry args={g.size} />
        </mesh>
      ))}
    </>
  );
};
