import React, { useEffect, useMemo, useRef } from 'react';
import * as THREE from 'three';
import { ROOM_KEY, useHomeStore } from '../../store/useHomeStore';
import { fx, getGlassMaterial, getGlowTexture, useDamped } from '../../scene/fx';
import { DEVICES, FLOOR_Y, ROOMS, roomCenter, roomSize } from '../../scene/layout';
import type { RoomZone } from '../../types/home.types';

// Température de couleur par pièce : chaude au salon/chambre, neutre en cuisine, froide au garage
const LIGHT_COLOR: Record<RoomZone, string> = {
  SALON: '#ffd29a',
  CUISINE: '#fff1d2',
  CHAMBRE: '#ffbd7d',
  GARAGE: '#e4efff',
};

/**
 * Une lampe "qui se sent" : lumière ponctuelle forte (unités physiques), diffuseur émissif,
 * halo additif, flaque de lumière au sol et vitres de la pièce qui s'illuminent la nuit.
 * Les ombres portées des lampes sont désactivées (6 rendus de plus par lampe sinon).
 */
const RoomLight: React.FC<{ zone: RoomZone }> = ({ zone }) => {
  const light = useHomeStore((s) => s[ROOM_KEY[zone]].light);
  const level = light.on ? light.brightness / 100 : 0;

  const pointRef = useRef<THREE.PointLight>(null);
  const poolRef = useRef<THREE.Mesh>(null);
  const haloRef = useRef<THREE.Sprite>(null);

  const color = LIGHT_COLOR[zone];
  const [cx, cz] = roomCenter(ROOMS[zone]);
  const [w, d] = roomSize(ROOMS[zone]);
  const pos = DEVICES.lamps[zone];
  const isTube = zone === 'GARAGE';

  const mats = useMemo(() => {
    const glow = getGlowTexture();
    const additive = { map: glow, color, transparent: true, opacity: 0, depthWrite: false, blending: THREE.AdditiveBlending };
    return {
      diffuser: new THREE.MeshStandardMaterial({ color: '#f5f5f4', emissive: color, emissiveIntensity: 0, roughness: 0.4 }),
      halo: new THREE.SpriteMaterial(additive),
      pool: new THREE.MeshBasicMaterial(additive),
    };
  }, [color]);
  useEffect(() => () => Object.values(mats).forEach((m) => m.dispose()), [mats]);

  const glass = getGlassMaterial(zone);
  useEffect(() => {
    glass.emissive.set(color);
  }, [glass, color]);

  // Fondu rapide mais perceptible (~0.4 s), comme un variateur LED
  useDamped(level, 9, (v) => {
    const n = fx.night;
    if (pointRef.current) pointRef.current.intensity = v * (16 + 20 * n);
    mats.diffuser.emissiveIntensity = v * 4.5;
    mats.halo.opacity = v * (0.35 + 0.55 * n);
    mats.pool.opacity = v * (0.22 + 0.5 * n);
    if (poolRef.current) poolRef.current.scale.setScalar(0.75 + 0.25 * v);
    if (haloRef.current) haloRef.current.visible = v > 0.01;
    glass.emissiveIntensity = v * (0.1 + 1.3 * n);
  });

  return (
    <group>
      <pointLight ref={pointRef} position={[pos[0], pos[1] - 0.15, pos[2]]} color={color} intensity={0} distance={8} decay={1.7} />

      {/* Luminaire */}
      {isTube ? (
        <group position={pos}>
          <mesh>
            <boxGeometry args={[1.7, 0.08, 0.22]} />
            <meshStandardMaterial color="#4b5563" metalness={0.6} roughness={0.4} />
          </mesh>
          <mesh position-y={-0.05} material={mats.diffuser}>
            <boxGeometry args={[1.6, 0.03, 0.14]} />
          </mesh>
        </group>
      ) : (
        <group position={pos}>
          <mesh position-y={0.32}>
            <cylinderGeometry args={[0.012, 0.012, 0.5, 6]} />
            <meshBasicMaterial color="#1f2937" />
          </mesh>
          <mesh>
            <cylinderGeometry args={[0.22, 0.42, 0.24, 20, 1, true]} />
            <meshStandardMaterial color="#1f2937" side={THREE.DoubleSide} roughness={0.5} />
          </mesh>
          <mesh position-y={-0.1} rotation-x={Math.PI / 2} material={mats.diffuser}>
            <circleGeometry args={[0.38, 20]} />
          </mesh>
        </group>
      )}
      <sprite ref={haloRef} position={[pos[0], pos[1] - 0.12, pos[2]]} scale={[1.9, 1.9, 1]} material={mats.halo} />

      {/* Tache de lumière au sol */}
      <mesh ref={poolRef} rotation-x={-Math.PI / 2} position={[cx, FLOOR_Y + 0.012, cz]} material={mats.pool}>
        <planeGeometry args={[w * 0.95, d * 0.95]} />
      </mesh>
    </group>
  );
};

export const RoomLights: React.FC = () => (
  <>
    {(Object.keys(ROOMS) as RoomZone[]).map((z) => (
      <RoomLight key={z} zone={z} />
    ))}
  </>
);
