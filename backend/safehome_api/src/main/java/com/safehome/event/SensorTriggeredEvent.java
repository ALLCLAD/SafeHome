package com.safehome.event;

import com.safehome.model.enums.DeviceType;
import com.safehome.model.enums.ZoneType;

/**
 * Publié quand un capteur passe de l'état repos à l'état détection
 * (fumée, fuite d'eau, mouvement). Déclenche les routines de type EVENT.
 */
public record SensorTriggeredEvent(Long deviceId, String deviceName, DeviceType type, ZoneType zone) {
}
