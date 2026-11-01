// Identifiant utilisé dans les messages globaux pour ignorer nos propres échos MQTT
export const MAQUETTE_SOURCE = 'MAQUETTE_3D';

// Clé du store correspondant à chaque pièce
export const ROOM_KEY = {
  SALON: 'livingRoom',
  CUISINE: 'kitchen',
  CHAMBRE: 'bedroom',
  GARAGE: 'garage',
} as const;

// Valeurs par défaut, surchargées par les variables d'environnement Vite (Vercel : Settings > Environment Variables)
export const DEFAULT_BROKER_URL: string = import.meta.env.VITE_MQTT_BROKER_URL || 'wss://broker.hivemq.com:8884/mqtt';
export const DEFAULT_TOPIC_PREFIX: string = import.meta.env.VITE_MQTT_TOPIC_PREFIX || 'safehome_charo_x789';
export const DEFAULT_API_URL: string = (import.meta.env.VITE_API_URL || 'https://safehome-l5c9.onrender.com').replace(/\/+$/, '');
