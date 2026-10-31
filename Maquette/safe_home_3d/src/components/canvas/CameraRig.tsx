import React, { useEffect, useMemo, useRef } from 'react';
import { useFrame, useThree } from '@react-three/fiber';
import { OrbitControls } from '@react-three/drei';
import * as THREE from 'three';
import { useHomeStore } from '../../store/useHomeStore';
import { clampDt } from '../../scene/fx';
import { CAMERA_PRESETS } from '../../scene/layout';

interface Controls extends THREE.EventDispatcher<{ start: object }> {
  target: THREE.Vector3;
  update: () => void;
}

/** Orbite libre + transitions douces vers les vues prédéfinies (interrompues dès que l'utilisateur reprend la main). */
export const CameraRig: React.FC = () => {
  const focus = useHomeStore((s) => s.focus);
  const controls = useThree((s) => s.controls) as unknown as Controls | null;
  const camera = useThree((s) => s.camera);
  const invalidate = useThree((s) => s.invalidate);
  const animating = useRef(true);
  const goal = useMemo(() => ({ pos: new THREE.Vector3(), target: new THREE.Vector3() }), []);

  useEffect(() => {
    const p = CAMERA_PRESETS[focus];
    goal.pos.set(...p.pos);
    goal.target.set(...p.target);
    animating.current = true;
    invalidate();
  }, [focus, goal, invalidate]);

  useEffect(() => {
    if (!controls) return;
    // Les contrôles arrivent après la première image : relancer la transition en attente
    invalidate();
    const stop = () => {
      animating.current = false;
    };
    controls.addEventListener('start', stop);
    return () => controls.removeEventListener('start', stop);
  }, [controls, invalidate]);

  useFrame((_, delta) => {
    if (!animating.current || !controls) return;
    const k = 1 - Math.exp(-3.5 * clampDt(delta));
    camera.position.lerp(goal.pos, k);
    controls.target.lerp(goal.target, k);
    controls.update();
    if (camera.position.distanceTo(goal.pos) < 0.02 && controls.target.distanceTo(goal.target) < 0.02) {
      animating.current = false;
    } else {
      invalidate();
    }
  });

  return (
    <OrbitControls
      makeDefault
      enableDamping
      dampingFactor={0.08}
      minDistance={6}
      maxDistance={48}
      maxPolarAngle={Math.PI / 2.15}
    />
  );
};
