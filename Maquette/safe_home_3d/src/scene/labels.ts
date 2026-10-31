import * as THREE from 'three';
import { useEffect } from 'react';
import { useFrame, useThree } from '@react-three/fiber';
import type { RoomZone } from '../types/home.types';
import { CEILING_Y, ROOMS, roomCenter } from './layout';

/**
 * Étiquettes HTML des pièces : rendues une seule fois dans le HUD, puis positionnées
 * à chaque image par <LabelProjector/> (simple écriture de transform, sans re-rendu React).
 */
export const labelElements = new Map<RoomZone, HTMLElement>();
export const labelBridge = { invalidate: () => {} };

const anchors = (Object.keys(ROOMS) as RoomZone[]).map((zone) => {
  const [x, z] = roomCenter(ROOMS[zone]);
  return { zone, pos: new THREE.Vector3(x, CEILING_Y + 0.55, z) };
});

const v = new THREE.Vector3();

export const LabelProjector = () => {
  const invalidate = useThree((s) => s.invalidate);
  useEffect(() => {
    labelBridge.invalidate = invalidate;
  }, [invalidate]);

  useFrame(({ camera, size }) => {
    for (const { zone, pos } of anchors) {
      const el = labelElements.get(zone);
      if (!el) continue;
      v.copy(pos).project(camera);
      if (v.z > 1) {
        el.style.visibility = 'hidden';
        continue;
      }
      el.style.visibility = 'visible';
      const x = ((v.x + 1) / 2) * size.width;
      const y = ((1 - v.y) / 2) * size.height;
      el.style.transform = `translate3d(${x.toFixed(1)}px, ${y.toFixed(1)}px, 0) translate(-50%, -50%)`;
    }
  });
  return null;
};
