import type { FocusTarget, RoomZone } from '../types/home.types';

export type Vec3 = [number, number, number];

// Repères verticaux : dalle (0 -> 0.2), revêtement de sol (0.2 -> 0.22), murs de 2.8 m
export const SLAB_Y = 0.2;
export const FLOOR_Y = 0.22;
export const WALL_H = 2.8;
export const WALL_T = 0.2;
export const CEILING_Y = SLAB_Y + WALL_H;

export interface Bounds {
  x0: number;
  x1: number;
  z0: number;
  z1: number;
}

/**
 * Plan "maison de poupée" 2x2 vu de l'avant-droite :
 *   CHAMBRE (arrière gauche)  | GARAGE (arrière droite, porte côté droit)
 *   SALON   (avant gauche)    | CUISINE (avant droite)
 * Le jardin s'étend à gauche du salon et de la chambre.
 */
export const ROOMS: Record<RoomZone, Bounds> = {
  SALON: { x0: -7, x1: 0, z0: 0, z1: 6 },
  CUISINE: { x0: 0, x1: 6, z0: 0, z1: 6 },
  CHAMBRE: { x0: -7, x1: 0, z0: -6, z1: 0 },
  GARAGE: { x0: 0, x1: 6, z0: -6, z1: 0 },
};

export const GARDEN: Bounds = { x0: -14.5, x1: -7.2, z0: -6.5, z1: 6.5 };

export const roomCenter = (b: Bounds): [number, number] => [(b.x0 + b.x1) / 2, (b.z0 + b.z1) / 2];
export const roomSize = (b: Bounds): [number, number] => [b.x1 - b.x0, b.z1 - b.z0];

export const ROOM_LABELS: Record<RoomZone, string> = {
  SALON: 'Salon',
  CUISINE: 'Cuisine',
  CHAMBRE: 'Chambre',
  GARAGE: 'Garage',
};

// Ouvertures (y relatif au sol fini)
export interface Opening {
  a: number;
  b: number;
  y0: number;
  y1: number;
  glass?: RoomZone; // fenêtre vitrée rattachée à une pièce (pour la lueur nocturne)
}

export const OPENINGS = {
  front: [
    { a: -4.05, b: -2.95, y0: 0, y1: 2.25 }, // porte d'entrée
    { a: -2.3, b: -0.7, y0: 0.9, y1: 2.2, glass: 'SALON' },
    { a: 1.6, b: 4.4, y0: 1.15, y1: 2.2, glass: 'CUISINE' },
  ],
  back: [
    { a: -5.2, b: -2.2, y0: 0.7, y1: 2.3, glass: 'CHAMBRE' }, // fenêtre avec volet roulant
    { a: 1.5, b: 3.5, y0: 1.6, y1: 2.2, glass: 'GARAGE' },
  ],
  left: [
    { a: 1.4, b: 4.6, y0: 0.25, y1: 2.3, glass: 'SALON' }, // baie vitrée sur le jardin
    { a: -4.2, b: -2.6, y0: 1.0, y1: 2.2, glass: 'CHAMBRE' },
  ],
  right: [
    { a: -5.1, b: -0.9, y0: 0, y1: 2.45 }, // porte de garage
    { a: 2.2, b: 3.8, y0: 1.15, y1: 2.2, glass: 'CUISINE' },
  ],
  salonChambre: [{ a: -1.9, b: -0.9, y0: 0, y1: 2.2 }],
  cuisineGarage: [{ a: 3.3, b: 4.3, y0: 0, y1: 2.2 }],
  salonCuisine: [{ a: 1.2, b: 4.8, y0: 0, y1: 2.35 }],
} satisfies Record<string, Opening[]>;

export const SHUTTER_WINDOW = OPENINGS.back[0];
export const GARAGE_DOOR = OPENINGS.right[0];
export const FRONT_DOOR = OPENINGS.front[0];

// Emplacements des équipements
export const DEVICES = {
  lamps: {
    SALON: [-3.5, CEILING_Y - 0.25, 3] as Vec3,
    CUISINE: [2.8, CEILING_Y - 0.25, 3] as Vec3,
    CHAMBRE: [-3.5, CEILING_Y - 0.25, -3] as Vec3,
    GARAGE: [3, CEILING_Y - 0.15, -3] as Vec3,
  } satisfies Record<RoomZone, Vec3>,
  thermostat: [-6.2, 1.6, 0.12] as Vec3,
  smokeDetector: [5.86, 2.55, 4.0] as Vec3,
  stove: [5.5, FLOOR_Y + 0.95, 4.5] as Vec3,
  sink: [5.55, FLOOR_Y + 0.95, 3.0] as Vec3,
  waterSensor: [5.05, FLOOR_Y, 3.0] as Vec3,
  pir: {
    SALON: { pos: [-6.85, 2.55, 5.85] as Vec3, yaw: Math.PI * 0.75 },
    CHAMBRE: { pos: [-6.85, 2.55, -0.15] as Vec3, yaw: Math.PI * 0.75 },
    GARAGE: { pos: [0.15, 2.55, -5.85] as Vec3, yaw: Math.PI * 0.25 },
  },
  gardenLamps: [
    [-9.2, 0, -3.8],
    [-11.8, 0, 1.2],
    [-2.0, 0, 9.6],
    [-5.0, 0, 9.6],
    [7.4, 0, 0.0],
  ] as Vec3[],
  beacons: [
    [-7, CEILING_Y + 0.12, 6],
    [6, CEILING_Y + 0.12, -6],
  ] as Vec3[],
};

// Vues caméra prédéfinies (position, cible)
export const CAMERA_PRESETS: Record<FocusTarget, { pos: Vec3; target: Vec3 }> = {
  ALL: { pos: [13, 19, 23], target: [-1.5, 0.5, 0.5] },
  SALON: { pos: [-0.2, 12.5, 14.5], target: [-3.5, 0.8, 3] },
  CUISINE: { pos: [9, 12.5, 13.8], target: [3, 0.8, 3] },
  CHAMBRE: { pos: [-0.8, 13.2, 6], target: [-3.5, 0.8, -3] },
  GARAGE: { pos: [13.8, 12.5, 5], target: [3, 0.8, -3] },
  JARDIN: { pos: [-3, 12, 16], target: [-10.5, 0.5, 0] },
};
