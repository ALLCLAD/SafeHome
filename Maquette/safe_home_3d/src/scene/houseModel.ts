import * as THREE from 'three';
import { mergeGeometries } from 'three/examples/jsm/utils/BufferGeometryUtils.js';
import { FLOOR_Y, OPENINGS, ROOMS, SLAB_Y, WALL_H, WALL_T, type Opening, type Vec3 } from './layout';

/**
 * Modèle statique de la maison : murs, sols, mobilier et jardin sont décrits comme une
 * liste de primitives puis fusionnés en UNE géométrie à couleurs par sommet.
 * Résultat : 1 seul appel de dessin pour tout le décor fixe.
 */

type Shape = 'box' | 'cyl' | 'cone' | 'ball';
interface Part {
  shape: Shape;
  // box : [largeur, hauteur, profondeur] | cyl : [rayon haut, hauteur, rayon bas] | cone : [rayon, hauteur] | ball : [rayon]
  size: number[];
  pos: Vec3;
  color: string;
  rot?: Vec3;
}

const C = {
  extWall: '#f2eee8',
  intWall: '#e7e2da',
  cap: '#3d4450',
  slab: '#7c828b',
  sill: '#4b5260',
  salonFloor: '#b98a5e',
  kitchenFloor: '#d7dadf',
  bedroomFloor: '#a47a5c',
  garageFloor: '#a3a8ae',
  wood: '#8a5a3b',
  darkWood: '#5b3a29',
  fabric: '#56708f',
  fabricLight: '#c8d3e0',
  white: '#f8fafc',
  charcoal: '#262b33',
  steel: '#9aa3ad',
  counter: '#eceff3',
  cabinet: '#3a4a5c',
  rug: '#c9b79c',
  leaf: '#4c8a43',
  leafDark: '#3b7337',
  trunk: '#6b4630',
  path: '#c9c3b8',
  asphalt: '#5d636b',
  deck: '#a8784f',
  hedge: '#3f7a3a',
  car: '#2563eb',
  carGlass: '#1f2937',
  tire: '#16181d',
};

const parts: Part[] = [];
const box = (size: Vec3, pos: Vec3, color: string, rot?: Vec3) => parts.push({ shape: 'box', size, pos, color, rot });
const cyl = (rTop: number, h: number, rBot: number, pos: Vec3, color: string, rot?: Vec3) =>
  parts.push({ shape: 'cyl', size: [rTop, h, rBot], pos, color, rot });
const ball = (r: number, pos: Vec3, color: string) => parts.push({ shape: 'ball', size: [r], pos, color });
const cone = (r: number, h: number, pos: Vec3, color: string) => parts.push({ shape: 'cone', size: [r, h], pos, color });

/** Mur aligné sur X (z fixe) ou sur Z (x fixe), découpé autour de ses ouvertures. */
const wall = (axis: 'x' | 'z', fixed: number, from: number, to: number, openings: Opening[], color: string) => {
  const seg = (a: number, b: number, y0: number, y1: number) => {
    if (b - a < 0.01 || y1 - y0 < 0.01) return;
    const mid = (a + b) / 2;
    const y = SLAB_Y + (y0 + y1) / 2;
    if (axis === 'x') box([b - a, y1 - y0, WALL_T], [mid, y, fixed], color);
    else box([WALL_T, y1 - y0, b - a], [fixed, y, mid], color);
  };
  let cursor = from;
  for (const o of [...openings].sort((p, q) => p.a - q.a)) {
    seg(cursor, o.a, 0, WALL_H);
    seg(o.a, o.b, 0, o.y0 + (FLOOR_Y - SLAB_Y));
    seg(o.a, o.b, o.y1 + (FLOOR_Y - SLAB_Y), WALL_H);
    // Appui de fenêtre
    if (o.y0 > 0.2) {
      const y = FLOOR_Y + o.y0 - 0.02;
      if (axis === 'x') box([o.b - o.a + 0.12, 0.05, WALL_T + 0.14], [(o.a + o.b) / 2, y, fixed], C.sill);
      else box([WALL_T + 0.14, 0.05, o.b - o.a + 0.12], [fixed, y, (o.a + o.b) / 2], C.sill);
    }
    cursor = o.b;
  }
  seg(cursor, to, 0, WALL_H);
  // Chaperon sombre qui souligne la coupe architecturale
  const len = to - from;
  const mid = (from + to) / 2;
  const capY = SLAB_Y + WALL_H + 0.03;
  if (axis === 'x') box([len, 0.06, WALL_T + 0.04], [mid, capY, fixed], C.cap);
  else box([WALL_T + 0.04, 0.06, len], [fixed, capY, mid], C.cap);
};

const buildParts = () => {
  const h = WALL_T / 2;
  const F = FLOOR_Y;

  // --- Dalle & sols ---
  box([13.6, SLAB_Y, 12.6], [-0.5, SLAB_Y / 2, 0], C.slab);
  const floorColor = { SALON: C.salonFloor, CUISINE: C.kitchenFloor, CHAMBRE: C.bedroomFloor, GARAGE: C.garageFloor };
  for (const [zone, b] of Object.entries(ROOMS) as [keyof typeof ROOMS, (typeof ROOMS)['SALON']][]) {
    box([b.x1 - b.x0, F - SLAB_Y, b.z1 - b.z0], [(b.x0 + b.x1) / 2, (SLAB_Y + F) / 2, (b.z0 + b.z1) / 2], floorColor[zone]);
  }

  // --- Murs extérieurs ---
  wall('x', 6, -7 - h, 6 + h, OPENINGS.front, C.extWall);
  wall('x', -6, -7 - h, 6 + h, OPENINGS.back, C.extWall);
  wall('z', -7, -6 + h, 6 - h, OPENINGS.left, C.extWall);
  wall('z', 6, -6 + h, 6 - h, OPENINGS.right, C.extWall);

  // --- Cloisons ---
  wall('x', 0, -7 + h, 0 - h, OPENINGS.salonChambre, C.intWall);
  wall('x', 0, 0 + h, 6 - h, OPENINGS.cuisineGarage, C.intWall);
  wall('z', 0, 0 + h, 6 - h, OPENINGS.salonCuisine, C.intWall);
  wall('z', 0, -6 + h, 0 - h, [], C.intWall);

  // --- Salon ---
  box([3.4, 0.012, 2.6], [-4.3, F + 0.006, 2.4], C.rug);
  box([2.2, 0.45, 0.45], [-4.3, F + 0.225, 0.38], C.darkWood); // meuble TV
  box([1.9, 1.05, 0.06], [-4.3, F + 1.35, 0.15], C.charcoal); // écran
  box([2.6, 0.42, 0.95], [-4.3, F + 0.21, 3.35], C.fabric); // canapé
  box([2.6, 0.55, 0.24], [-4.3, F + 0.68, 3.72], C.fabric);
  box([0.24, 0.62, 0.95], [-5.48, F + 0.31, 3.35], C.fabric);
  box([0.24, 0.62, 0.95], [-3.12, F + 0.31, 3.35], C.fabric);
  box([1.0, 0.12, 0.7], [-4.85, F + 0.48, 3.25], C.fabricLight);
  box([1.0, 0.12, 0.7], [-3.75, F + 0.48, 3.25], C.fabricLight);
  box([1.3, 0.07, 0.7], [-4.3, F + 0.42, 1.9], C.wood); // table basse
  box([1.1, 0.36, 0.5], [-4.3, F + 0.18, 1.9], C.darkWood);
  box([0.9, 0.42, 0.85], [-6.2, F + 0.21, 1.4], C.fabricLight); // fauteuil
  box([0.9, 0.5, 0.2], [-6.2, F + 0.62, 1.0], C.fabricLight);
  cyl(0.22, 0.45, 0.18, [-6.45, F + 0.22, 5.45], C.charcoal); // plante
  ball(0.45, [-6.45, F + 0.85, 5.45], C.leaf);
  box([0.4, 1.9, 1.2], [-0.35, F + 0.95, 5.35], C.darkWood); // bibliothèque

  // --- Cuisine ---
  box([0.75, 1.9, 0.75], [5.5, F + 0.95, 0.55], C.steel); // réfrigérateur
  box([0.65, 0.9, 4.2], [5.55, F + 0.45, 3.1], C.cabinet); // plan de travail mural
  box([0.72, 0.05, 4.25], [5.53, F + 0.925, 3.1], C.counter);
  box([0.5, 0.03, 0.8], [5.5, F + 0.955, 3.0], C.steel); // évier
  cyl(0.025, 0.35, 0.025, [5.8, F + 1.12, 3.0], C.steel);
  box([0.55, 0.03, 0.62], [5.5, F + 0.955, 4.5], C.charcoal); // plaque de cuisson
  box([0.5, 0.38, 0.8], [5.68, 2.25, 4.5], C.steel); // hotte
  box([0.38, 0.6, 1.8], [5.75, 2.1, 2.2], C.cabinet); // placards hauts
  box([2.0, 0.9, 0.9], [2.8, F + 0.45, 3.0], C.cabinet); // îlot
  box([2.2, 0.05, 1.08], [2.8, F + 0.925, 3.0], C.counter);
  for (const x of [2.1, 2.8, 3.5]) {
    cyl(0.18, 0.06, 0.18, [x, F + 0.66, 3.85], C.darkWood);
    cyl(0.04, 0.63, 0.12, [x, F + 0.315, 3.85], C.charcoal);
  }
  box([1.2, 0.05, 0.8], [1.2, F + 0.75, 5.1], C.wood); // table repas
  box([0.1, 0.72, 0.6], [1.2, F + 0.36, 5.1], C.darkWood);

  // --- Chambre ---
  box([3.0, 0.012, 2.4], [-1.9, F + 0.006, -3.2], C.rug);
  box([2.2, 0.35, 1.8], [-1.3, F + 0.175, -3.2], C.darkWood); // lit
  box([2.05, 0.25, 1.7], [-1.3, F + 0.47, -3.2], C.white);
  box([1.35, 0.07, 1.74], [-1.7, F + 0.62, -3.2], '#8fa8c8'); // couette
  box([0.36, 0.14, 0.62], [-0.48, F + 0.66, -2.78], C.white);
  box([0.36, 0.14, 0.62], [-0.48, F + 0.66, -3.62], C.white);
  box([0.12, 1.0, 2.0], [-0.17, F + 0.6, -3.2], C.wood); // tête de lit
  box([0.45, 0.5, 0.45], [-0.4, F + 0.25, -1.85], C.wood);
  box([0.45, 0.5, 0.45], [-0.4, F + 0.25, -4.55], C.wood);
  box([0.62, 2.1, 1.4], [-6.6, F + 1.05, -1.0], C.wood); // armoire
  box([1.4, 0.05, 0.6], [-3.7, F + 0.75, -5.45], C.wood); // bureau
  box([1.3, 0.72, 0.08], [-3.7, F + 0.36, -5.7], C.darkWood);
  box([0.45, 0.45, 0.45], [-3.7, F + 0.23, -4.95], C.charcoal);

  // --- Garage ---
  box([3.9, 0.55, 1.75], [2.9, F + 0.55, -3.0], C.car); // voiture
  box([2.1, 0.5, 1.55], [2.7, F + 1.07, -3.0], C.carGlass);
  for (const x of [1.65, 4.15]) {
    for (const z of [-3.85, -2.15]) cyl(0.33, 0.24, 0.33, [x, F + 0.33, z], C.tire, [Math.PI / 2, 0, 0]);
  }
  box([2.6, 1.8, 0.45], [1.7, F + 0.9, -5.65], C.steel); // étagères
  for (const y of [0.5, 1.0, 1.5]) box([2.6, 0.04, 0.48], [1.7, F + y, -5.63], C.charcoal);
  box([0.65, 0.9, 1.7], [0.42, F + 0.45, -1.3], C.darkWood); // établi

  // --- Extérieurs ---
  box([1.6, 0.12, 0.9], [-3.5, 0.06, 6.55], C.path); // marche d'entrée
  box([1.4, 0.03, 7.4], [-3.5, 0.015, 10.6], C.path); // allée piétonne
  box([10, 0.03, 4.4], [11, 0.015, -3], C.asphalt); // allée du garage
  box([3.0, 0.08, 4.6], [-8.75, 0.04, 3.0], C.deck); // terrasse
  box([1.1, 0.05, 1.1], [-8.8, 0.78, 3.0], C.white); // table de jardin
  cyl(0.05, 0.72, 0.05, [-8.8, 0.42, 3.0], C.charcoal);
  for (const z of [2.0, 4.0]) box([0.5, 0.45, 0.5], [-8.8, 0.3, z], C.charcoal);
  for (const [x, z] of [[-9.6, -1.2], [-10.8, -3.0], [-11.6, -1.0], [-10.2, 0.6]]) {
    cyl(0.32, 0.04, 0.32, [x, 0.02, z], C.path); // pas japonais
  }
  // Arbres
  for (const [x, z, s] of [[-12.6, -4.4, 1.15], [-12.9, 3.8, 1.0], [-10.4, -5.4, 0.8], [9.5, 3.5, 0.9], [-1.0, 11.5, 0.75]]) {
    cyl(0.12 * s, 1.7 * s, 0.2 * s, [x, 0.85 * s, z], C.trunk);
    ball(1.15 * s, [x, 2.3 * s, z], C.leaf);
    ball(0.8 * s, [x + 0.4 * s, 2.95 * s, z - 0.25 * s], C.leafDark);
  }
  cone(0.7, 2.6, [-13.6, 1.3, -0.5], C.leafDark);
  cone(0.6, 2.2, [-13.6, 1.1, 1.3], C.leafDark);
  // Haies & clôture
  box([0.6, 0.9, 12.6], [-14.6, 0.45, 0], C.hedge);
  box([7.0, 0.9, 0.6], [-11.1, 0.45, -6.8], C.hedge);
  box([7.0, 0.9, 0.6], [-11.1, 0.45, 6.8], C.hedge);
  box([4.6, 0.7, 0.5], [2.6, 0.35, 7.6], C.hedge);
  return parts;
};

const geometryFor = (p: Part): THREE.BufferGeometry => {
  switch (p.shape) {
    case 'box': return new THREE.BoxGeometry(p.size[0], p.size[1], p.size[2]);
    case 'cyl': return new THREE.CylinderGeometry(p.size[0], p.size[2], p.size[1], 14);
    case 'cone': return new THREE.ConeGeometry(p.size[0], p.size[1], 10);
    case 'ball': return new THREE.IcosahedronGeometry(p.size[0], 1);
  }
};

/** Fusionne toutes les primitives en une géométrie unique (couleurs par sommet). */
export const buildHouseGeometry = (extraPoles: Vec3[] = []) => {
  parts.length = 0;
  buildParts();
  for (const [x, , z] of extraPoles) {
    cyl(0.05, 1.9, 0.07, [x, 0.95, z], C.charcoal);
    cyl(0.16, 0.06, 0.16, [x, 0.03, z], C.charcoal);
  }

  const color = new THREE.Color();
  const m = new THREE.Matrix4();
  const q = new THREE.Quaternion();
  const e = new THREE.Euler();
  const one = new THREE.Vector3(1, 1, 1);

  const geos = parts.map((p) => {
    // Toutes les géométries doivent avoir le même format (non indexé) pour être fusionnées
    const base = geometryFor(p);
    const g = base.index ? base.toNonIndexed() : base;
    q.setFromEuler(e.set(...(p.rot ?? [0, 0, 0])));
    m.compose(new THREE.Vector3(...p.pos), q, one);
    g.applyMatrix4(m);
    color.set(p.color);
    const count = g.attributes.position.count;
    const colors = new Float32Array(count * 3);
    for (let i = 0; i < count; i++) {
      colors[i * 3] = color.r;
      colors[i * 3 + 1] = color.g;
      colors[i * 3 + 2] = color.b;
    }
    g.setAttribute('color', new THREE.BufferAttribute(colors, 3));
    g.deleteAttribute('uv');
    return g;
  });

  const merged = mergeGeometries(geos, false)!;
  geos.forEach((g) => g.dispose());
  merged.computeBoundingSphere();
  return merged;
};
