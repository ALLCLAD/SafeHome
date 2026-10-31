import React, { useEffect } from 'react';
import { Canvas } from '@react-three/fiber';
import { useShallow } from 'zustand/react/shallow';
import { CameraRig } from './components/canvas/CameraRig';
import { SkyAndLighting } from './components/canvas/SkyAndLighting';
import { HouseModel } from './components/canvas/HouseModel';
import { RoomLights } from './components/canvas/RoomLights';
import { AlertEffects } from './components/canvas/AlertEffects';
import { RoomOverlays } from './components/canvas/RoomOverlays';
import { FrontDoor } from './components/devices/FrontDoor';
import { GarageDoor } from './components/devices/GarageDoor';
import { Shutter } from './components/devices/Shutter';
import { PirSensor } from './components/devices/PirSensor';
import { SmokeAlarm } from './components/devices/SmokeAlarm';
import { WaterLeak } from './components/devices/WaterLeak';
import { Thermostat3D } from './components/devices/Thermostat3D';
import { HUD } from './components/ui/HUD';
import { DEVICES, CAMERA_PRESETS } from './scene/layout';
import { mqttService } from './services/mqttService';
import { startBackendMonitor } from './services/backendService';
import { startThermalSimulation, useHomeStore } from './store/useHomeStore';

const MotionSensors: React.FC = () => {
  const s = useHomeStore(
    useShallow((st) => ({
      armed: st.security.armed,
      salon: st.livingRoom.pir.motion,
      chambre: st.bedroom.pir.motion,
      garage: st.garage.pir.motion,
    })),
  );
  return (
    <>
      <PirSensor position={DEVICES.pir.SALON.pos} yaw={DEVICES.pir.SALON.yaw} motion={s.salon} armed={s.armed} />
      <PirSensor position={DEVICES.pir.CHAMBRE.pos} yaw={DEVICES.pir.CHAMBRE.yaw} motion={s.chambre} armed={s.armed} />
      <PirSensor position={DEVICES.pir.GARAGE.pos} yaw={DEVICES.pir.GARAGE.yaw} motion={s.garage} armed={s.armed} />
    </>
  );
};

export const App: React.FC = () => {
  useEffect(() => {
    // Le jumeau numérique se connecte au broker HiveMQ dès l'ouverture
    mqttService.init();
    startBackendMonitor();
    startThermalSimulation();
  }, []);

  return (
    <div className="relative h-screen w-screen overflow-hidden bg-slate-950">
      <Canvas
        // Rendu à la demande : aucune image calculée quand rien ne bouge (CPU/GPU au repos)
        frameloop="demand"
        shadows="percentage"
        dpr={[1, 1.75]}
        gl={{ antialias: true, powerPreference: 'high-performance', stencil: false }}
        camera={{ position: CAMERA_PRESETS.ALL.pos, fov: 40, near: 0.5, far: 300 }}
        className="h-full w-full"
      >
        <SkyAndLighting />
        <HouseModel />
        <RoomLights />

        <FrontDoor />
        <GarageDoor />
        <Shutter />
        <Thermostat3D />
        <SmokeAlarm />
        <WaterLeak />
        <MotionSensors />

        <AlertEffects />
        <RoomOverlays />
        <CameraRig />
      </Canvas>

      <HUD />
    </div>
  );
};

export default App;
