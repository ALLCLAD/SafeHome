export type ConnectionMode = 'MOCK' | 'BROKER';
export type MqttStatus = 'DISCONNECTED' | 'CONNECTING' | 'CONNECTED' | 'ERROR';
// Backend Spring Boot sur Render (plan gratuit : mis en veille après 15 min d'inactivité)
export type BackendStatus = 'UNKNOWN' | 'WAKING' | 'ONLINE' | 'OFFLINE';

export type SecurityLevel = 'SECURE' | 'WARNING' | 'CRITICAL';

// Zones alignées sur l'enum ZoneType du backend (+ le jardin, extérieur)
export type RoomZone = 'SALON' | 'CUISINE' | 'CHAMBRE' | 'GARAGE';
export type ZoneId = RoomZone | 'JARDIN';
export type FocusTarget = 'ALL' | ZoneId;

export type TimeOfDay = 'DAY' | 'NIGHT';

// Scénarios 1-clic, identiques à PresetScenario côté Spring Boot
export type PresetScenario = 'DEPART_ABSENCE' | 'NUIT' | 'SECURITE_INCENDIE';

// Origine d'un changement d'état : action locale (maquette) ou commande reçue du broker
export type Origin = 'local' | 'remote';

// Segment de topic {zone}/{device} : safehome_charo_x789/home/{zone}/{device}/status
export type DeviceKey =
  | 'salon/light'
  | 'salon/door'
  | 'salon/thermostat'
  | 'salon/pir'
  | 'cuisine/light'
  | 'cuisine/smoke'
  | 'cuisine/water'
  | 'chambre/light'
  | 'chambre/shutter'
  | 'chambre/window'
  | 'chambre/pir'
  | 'garage/light'
  | 'garage/door'
  | 'garage/pir';

export interface LightState {
  on: boolean;
  brightness: number; // 0 - 100
}

export interface DoorState {
  locked: boolean;
  open: boolean;
}

export interface ThermostatState {
  targetTemp: number;
  currentTemp: number;
  mode: 'AUTO' | 'MANUAL';
}

export interface PirSensorState {
  motion: boolean;
  lastDetected?: string;
}

export interface SmokeSensorState {
  alert: boolean;
  ppm: number;
}

export type EventSeverity = 'INFO' | 'WARNING' | 'DANGER' | 'SUCCESS';
export type EventCategory = 'SYSTEM' | 'DEVICE' | 'ALERT' | 'MQTT' | 'SCENARIO';

export interface HomeEvent {
  id: string;
  timestamp: string;
  source: string;
  message: string;
  severity: EventSeverity;
  category: EventCategory;
  topic?: string;
}

export type AlertKind = 'FIRE' | 'WATER' | 'INTRUSION' | 'MOTION' | 'WINDOW' | 'AIR';

export interface ActiveAlert {
  zone: RoomZone;
  kind: AlertKind;
  severity: 'WARNING' | 'CRITICAL';
  message: string;
}

export interface HomeState {
  connectionMode: ConnectionMode;
  mqttStatus: MqttStatus;
  brokerUrl: string;
  topicPrefix: string;
  apiUrl: string;
  backendStatus: BackendStatus;

  // Affichage
  timeOfDay: TimeOfDay;
  focus: FocusTarget;
  showLabels: boolean;

  livingRoom: {
    light: LightState;
    door: DoorState;
    thermostat: ThermostatState;
    pir: PirSensorState;
    airQualityPpm: number;
    humidity: number;
  };

  kitchen: {
    light: LightState;
    smoke: SmokeSensorState;
    water: { leakDetected: boolean };
  };

  bedroom: {
    light: LightState;
    shutter: { position: number }; // 0 fermé -> 100 ouvert
    window: { open: boolean };
    pir: PirSensorState;
  };

  garage: {
    light: LightState;
    door: DoorState;
    pir: PirSensorState;
  };

  security: {
    armed: boolean; // détecteurs armés (mode Départ) : un mouvement devient une intrusion
    alarm: boolean; // sirène / verrouillage d'urgence
  };

  activeScenario: { name: PresetScenario; by: string; at: string; ts: number } | null;

  events: HomeEvent[];

  // Connexion
  setConnectionMode: (mode: ConnectionMode) => void;
  setMqttStatus: (status: MqttStatus) => void;
  setBrokerConfig: (url: string, prefix: string) => void;
  setApiUrl: (url: string) => void;
  setBackendStatus: (status: BackendStatus) => void;

  // Affichage
  setTimeOfDay: (t: TimeOfDay) => void;
  setFocus: (f: FocusTarget) => void;
  toggleLabels: () => void;

  // Équipements
  setLight: (zone: RoomZone, patch: Partial<LightState>) => void;
  setDoor: (zone: 'SALON' | 'GARAGE', patch: Partial<DoorState>) => void;
  setThermostat: (patch: Partial<Pick<ThermostatState, 'targetTemp' | 'mode'>>) => void;
  setShutter: (position: number) => void;
  setWindow: (open: boolean) => void;
  setMotion: (zone: 'SALON' | 'CHAMBRE' | 'GARAGE', motion: boolean) => void;
  setSmoke: (alert: boolean, ppm?: number) => void;
  setWaterLeak: (leak: boolean) => void;
  setAirQuality: (ppm: number) => void;

  // Sécurité & scénarios
  setArmed: (armed: boolean) => void;
  triggerAlarm: (origin?: Origin) => void;
  runScenario: (name: PresetScenario, origin?: Origin, by?: string) => void;
  resetAlerts: () => void;

  // Journal
  addEvent: (source: string, message: string, severity?: EventSeverity, category?: EventCategory, topic?: string) => void;
  clearEvents: () => void;
}
