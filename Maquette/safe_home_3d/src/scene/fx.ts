import { useEffect, useRef } from 'react';
import { useFrame, useThree } from '@react-three/fiber';
import * as THREE from 'three';
import type { RoomZone } from '../types/home.types';

/**
 * Ressources partagées de la scène.
 * Le rendu tourne en `frameloop="demand"` : une image n'est calculée que si quelque chose bouge.
 * Chaque animation demande donc elle-même les images dont elle a besoin (invalidate).
 */

// Facteur jour/nuit lissé (0 = plein jour, 1 = nuit) mis à jour par <SkyAndLighting/>
export const fx = { night: 0 };

// Au-delà, on considère que l'image précédente date d'une pause : on évite les sauts d'animation
const MAX_DT = 1 / 30;
export const clampDt = (dt: number) => Math.min(dt, MAX_DT);

let glowTexture: THREE.Texture | null = null;
/** Dégradé radial doux, utilisé pour les halos, flaques de lumière et faisceaux. */
export const getGlowTexture = () => {
  if (glowTexture) return glowTexture;
  const size = 128;
  const canvas = document.createElement('canvas');
  canvas.width = canvas.height = size;
  const ctx = canvas.getContext('2d')!;
  const g = ctx.createRadialGradient(size / 2, size / 2, 0, size / 2, size / 2, size / 2);
  g.addColorStop(0, 'rgba(255,255,255,1)');
  g.addColorStop(0.25, 'rgba(255,255,255,0.55)');
  g.addColorStop(0.6, 'rgba(255,255,255,0.12)');
  g.addColorStop(1, 'rgba(255,255,255,0)');
  ctx.fillStyle = g;
  ctx.fillRect(0, 0, size, size);
  glowTexture = new THREE.CanvasTexture(canvas);
  glowTexture.colorSpace = THREE.SRGBColorSpace;
  return glowTexture;
};

let smokeTexture: THREE.Texture | null = null;
/** Volute de fumée irrégulière générée une fois (aucun fichier à charger). */
export const getSmokeTexture = () => {
  if (smokeTexture) return smokeTexture;
  const size = 128;
  const canvas = document.createElement('canvas');
  canvas.width = canvas.height = size;
  const ctx = canvas.getContext('2d')!;
  for (let i = 0; i < 14; i++) {
    const x = size / 2 + (Math.random() - 0.5) * size * 0.4;
    const y = size / 2 + (Math.random() - 0.5) * size * 0.4;
    const r = size * (0.18 + Math.random() * 0.22);
    const g = ctx.createRadialGradient(x, y, 0, x, y, r);
    g.addColorStop(0, 'rgba(255,255,255,0.35)');
    g.addColorStop(1, 'rgba(255,255,255,0)');
    ctx.fillStyle = g;
    ctx.fillRect(0, 0, size, size);
  }
  smokeTexture = new THREE.CanvasTexture(canvas);
  smokeTexture.colorSpace = THREE.SRGBColorSpace;
  return smokeTexture;
};

// Vitres : un matériau par pièce pour que les fenêtres s'illuminent quand la lampe est allumée
const glass: Partial<Record<RoomZone, THREE.MeshStandardMaterial>> = {};
export const getGlassMaterial = (zone: RoomZone) =>
  (glass[zone] ??= new THREE.MeshStandardMaterial({
    color: '#a9c7dd',
    roughness: 0.08,
    metalness: 0.1,
    transparent: true,
    opacity: 0.32,
    emissive: '#ffcf8a',
    emissiveIntensity: 0,
    depthWrite: false,
  }));

/**
 * Lisse une valeur vers sa cible (amortissement exponentiel) et ne réclame des images
 * que tant qu'elle n'est pas arrivée : zéro coût GPU au repos.
 */
export const useDamped = (
  target: number,
  lambda: number,
  onUpdate: (value: number, dt: number) => void,
  epsilon = 0.001,
) => {
  const value = useRef(target);
  const invalidate = useThree((s) => s.invalidate);
  const cb = useRef(onUpdate);
  cb.current = onUpdate;

  useEffect(() => {
    invalidate();
  }, [target, invalidate]);

  useFrame((_, delta) => {
    const dt = clampDt(delta);
    const diff = target - value.current;
    if (Math.abs(diff) > epsilon) {
      value.current = THREE.MathUtils.damp(value.current, target, lambda, dt);
      invalidate();
    } else {
      value.current = target;
    }
    cb.current(value.current, dt);
  });

  return value;
};

/**
 * Demande des images en continu tant que la condition est vraie (alertes, sirène, PIR...).
 * La condition est réévaluée à chaque image : un fondu de sortie s'arrête de lui-même.
 */
export const useContinuous = (isActive: () => boolean) => {
  const invalidate = useThree((s) => s.invalidate);
  const check = useRef(isActive);
  check.current = isActive;
  useEffect(() => {
    if (check.current()) invalidate();
  });
  useFrame(() => {
    if (check.current()) invalidate();
  });
};
