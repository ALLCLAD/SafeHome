import React, { useEffect, useMemo, useRef } from 'react';
import { useThree } from '@react-three/fiber';
import * as THREE from 'three';
import { useHomeStore } from '../../store/useHomeStore';
import { fx, getGlowTexture, useDamped } from '../../scene/fx';
import { DEVICES } from '../../scene/layout';

// Deux ambiances complètes, interpolées en continu lors de la bascule jour / nuit
const DAY = {
  sky: new THREE.Color('#a9d0ef'),
  hemiSky: new THREE.Color('#e0efff'),
  hemiGround: new THREE.Color('#6b7a45'),
  hemi: 1.15,
  sun: 2.7,
  sunColor: new THREE.Color('#fff2d8'),
  sunPos: new THREE.Vector3(16, 26, 14),
};
const NIGHT = {
  sky: new THREE.Color('#0a1024'),
  hemiSky: new THREE.Color('#3a4d80'),
  hemiGround: new THREE.Color('#141a26'),
  hemi: 0.95,
  sun: 1.0,
  sunColor: new THREE.Color('#9fb6ff'),
  sunPos: new THREE.Vector3(-14, 22, -12),
};

const STAR_COUNT = 700;

export const SkyAndLighting: React.FC = () => {
  const timeOfDay = useHomeStore((s) => s.timeOfDay);
  const scene = useThree((s) => s.scene);

  const hemiRef = useRef<THREE.HemisphereLight>(null);
  const sunRef = useRef<THREE.DirectionalLight>(null);
  const sunDiscRef = useRef<THREE.MeshBasicMaterial>(null);
  const moonDiscRef = useRef<THREE.MeshBasicMaterial>(null);
  const starsRef = useRef<THREE.PointsMaterial>(null);
  const starsObj = useRef<THREE.Points>(null);

  // Matériaux partagés par tous les lampadaires : une seule mise à jour par image
  const lamp = useMemo(() => {
    const glow = getGlowTexture();
    const additive = { map: glow, color: '#ffcf80', transparent: true, opacity: 0, depthWrite: false, blending: THREE.AdditiveBlending };
    return {
      head: new THREE.MeshStandardMaterial({ color: '#fff7e0', emissive: '#ffd18a', emissiveIntensity: 0 }),
      halo: new THREE.SpriteMaterial(additive),
      pool: new THREE.MeshBasicMaterial(additive),
    };
  }, []);
  useEffect(() => () => Object.values(lamp).forEach((m) => m.dispose()), [lamp]);

  const background = useMemo(() => DAY.sky.clone(), []);
  const fog = useMemo(() => new THREE.Fog(DAY.sky.clone(), 55, 130), []);
  const tmp = useMemo(() => new THREE.Vector3(), []);

  useEffect(() => {
    scene.background = background;
    scene.fog = fog;
    return () => {
      scene.background = null;
      scene.fog = null;
    };
  }, [scene, background, fog]);

  const stars = useMemo(() => {
    const pos = new Float32Array(STAR_COUNT * 3);
    for (let i = 0; i < STAR_COUNT; i++) {
      const theta = Math.random() * Math.PI * 2;
      const phi = Math.acos(0.15 + Math.random() * 0.85); // hémisphère supérieur uniquement
      const r = 110;
      pos[i * 3] = r * Math.sin(phi) * Math.cos(theta);
      pos[i * 3 + 1] = r * Math.cos(phi);
      pos[i * 3 + 2] = r * Math.sin(phi) * Math.sin(theta);
    }
    const g = new THREE.BufferGeometry();
    g.setAttribute('position', new THREE.BufferAttribute(pos, 3));
    return g;
  }, []);
  useEffect(() => () => stars.dispose(), [stars]);

  useDamped(timeOfDay === 'NIGHT' ? 1 : 0, 2.4, (n) => {
    fx.night = n;
    background.lerpColors(DAY.sky, NIGHT.sky, n);
    fog.color.copy(background);
    if (hemiRef.current) {
      hemiRef.current.color.lerpColors(DAY.hemiSky, NIGHT.hemiSky, n);
      hemiRef.current.groundColor.lerpColors(DAY.hemiGround, NIGHT.hemiGround, n);
      hemiRef.current.intensity = THREE.MathUtils.lerp(DAY.hemi, NIGHT.hemi, n);
    }
    if (sunRef.current) {
      // Le soleil se couche puis la lune se lève : creux d'intensité au milieu de la transition
      const dip = 1 - Math.sin(n * Math.PI) * 0.7;
      sunRef.current.intensity = THREE.MathUtils.lerp(DAY.sun, NIGHT.sun, n) * dip;
      sunRef.current.color.lerpColors(DAY.sunColor, NIGHT.sunColor, n);
      sunRef.current.position.copy(tmp.copy(DAY.sunPos).lerp(NIGHT.sunPos, n));
    }
    if (sunDiscRef.current) sunDiscRef.current.opacity = 1 - n;
    if (moonDiscRef.current) moonDiscRef.current.opacity = n;
    if (starsRef.current) starsRef.current.opacity = Math.max(0, n * 1.2 - 0.2);
    if (starsObj.current) starsObj.current.visible = n > 0.05;
    // Éclairage extérieur automatique (crépusculaire)
    const lamps = THREE.MathUtils.smoothstep(n, 0.3, 0.9);
    lamp.head.emissiveIntensity = lamps * 3;
    lamp.halo.opacity = lamps * 0.85;
    lamp.pool.opacity = lamps * 0.55;
  });

  return (
    <>
      <hemisphereLight ref={hemiRef} args={[DAY.hemiSky, DAY.hemiGround, DAY.hemi]} />
      <directionalLight
        ref={sunRef}
        position={DAY.sunPos.toArray()}
        intensity={DAY.sun}
        castShadow
        shadow-mapSize={[2048, 2048]}
        shadow-camera-left={-20}
        shadow-camera-right={20}
        shadow-camera-top={20}
        shadow-camera-bottom={-20}
        shadow-camera-near={1}
        shadow-camera-far={80}
        shadow-bias={-0.0005}
        shadow-normalBias={0.03}
      />

      {/* Astres */}
      <mesh position={DAY.sunPos.clone().multiplyScalar(3.2).toArray()}>
        <sphereGeometry args={[3.2, 16, 12]} />
        <meshBasicMaterial ref={sunDiscRef} color="#fff4c2" transparent fog={false} />
      </mesh>
      <mesh position={NIGHT.sunPos.clone().multiplyScalar(3.4).toArray()}>
        <sphereGeometry args={[2.4, 16, 12]} />
        <meshBasicMaterial ref={moonDiscRef} color="#e7ecff" transparent opacity={0} fog={false} />
      </mesh>
      <points ref={starsObj} geometry={stars} visible={false}>
        <pointsMaterial ref={starsRef} color="#ffffff" size={1.6} sizeAttenuation={false} transparent opacity={0} depthWrite={false} fog={false} />
      </points>

      {/* Lampadaires du jardin et de l'allée (sans lumière dynamique : halo + tache au sol) */}
      {DEVICES.gardenLamps.map(([x, , z], i) => (
        <group key={i} position={[x, 0, z]}>
          <mesh position-y={1.98} material={lamp.head}>
            <sphereGeometry args={[0.14, 12, 10]} />
          </mesh>
          <sprite position-y={1.98} scale={[1.6, 1.6, 1]} material={lamp.halo} />
          <mesh rotation-x={-Math.PI / 2} position-y={0.035} material={lamp.pool}>
            <planeGeometry args={[3.4, 3.4]} />
          </mesh>
        </group>
      ))}
    </>
  );
};
