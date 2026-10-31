import React from 'react';
import type { ThreeEvent } from '@react-three/fiber';
import { useHomeStore } from '../../store/useHomeStore';
import { LabelProjector } from '../../scene/labels';
import { FLOOR_Y, GARDEN, ROOMS, roomCenter, roomSize } from '../../scene/layout';
import type { FocusTarget, RoomZone } from '../../types/home.types';

/** Zone de clic invisible : un clic (sans glisser) sur une pièce y centre la caméra. */
const HitArea: React.FC<{ target: FocusTarget; x: number; z: number; w: number; d: number }> = ({ target, x, z, w, d }) => {
  const setFocus = useHomeStore((s) => s.setFocus);
  const onClick = (e: ThreeEvent<MouseEvent>) => {
    if (e.delta > 5) return; // c'était une rotation de caméra
    e.stopPropagation();
    setFocus(target);
  };
  return (
    <mesh rotation-x={-Math.PI / 2} position={[x, FLOOR_Y + 0.03, z]} onClick={onClick}>
      <planeGeometry args={[w, d]} />
      <meshBasicMaterial colorWrite={false} depthWrite={false} />
    </mesh>
  );
};

export const RoomOverlays: React.FC = () => {
  const [gx, gz] = roomCenter(GARDEN);
  const [gw, gd] = roomSize(GARDEN);
  return (
    <>
      {(Object.keys(ROOMS) as RoomZone[]).map((zone) => {
        const [x, z] = roomCenter(ROOMS[zone]);
        const [w, d] = roomSize(ROOMS[zone]);
        return <HitArea key={zone} target={zone} x={x} z={z} w={w - 0.2} d={d - 0.2} />;
      })}
      <HitArea target="JARDIN" x={gx} z={gz} w={gw} d={gd} />
      <LabelProjector />
    </>
  );
};
