package com.safehome.dto.response.device;

import com.safehome.model.Device;
import com.safehome.model.enums.DeviceType;
import com.safehome.model.enums.ZoneType;
import io.swagger.v3.oas.annotations.media.Schema;

import java.time.LocalDateTime;

/**
 * DTO record représentant un équipement renvoyé à l'application Flutter.
 * Fournit les informations complètes sur son type, sa localisation et son statut en direct.
 *
 * @param id L'identifiant unique de l'équipement en base de données.
 * @param name Le nom convivial de l'équipement (ex: "Lumière Principale").
 * @param zone La pièce ou zone associée (SALON, CUISINE, CHAMBRE, GARAGE).
 * @param type Le type matériel (LIGHT, LOCK, SHUTTER, THERMOSTAT, PIR, etc.).
 * @param stateValue L'état actuel au format JSON string (ex: "{\"state\":\"ON\"}").
 * @param isOnline Indique si l'équipement est joignable sur le réseau.
 * @param lastUpdated Horodatage de la dernière synchronisation d'état.
 */
@Schema(description = "Représentation d'un équipement connecté")
public record DeviceResponse(
        @Schema(description = "Identifiant primaire de l'équipement", example = "1")
        Long id,

        @Schema(description = "Libellé de l'appareil", example = "Lumière Salon")
        String name,

        @Schema(description = "Zone de la maison", example = "SALON")
        ZoneType zone,

        @Schema(description = "Type matériel", example = "LIGHT")
        DeviceType type,

        @Schema(description = "Valeur d'état sérialisée", example = "{\"state\":\"ON\"}")
        String stateValue,

        @Schema(description = "Indicateur de connexion active", example = "true")
        Boolean isOnline,

        @Schema(description = "Horodatage de la dernière mise à jour")
        LocalDateTime lastUpdated
) {
    public static DeviceResponse fromEntity(Device device) {
        return new DeviceResponse(
                device.getId(),
                device.getName(),
                device.getZone(),
                device.getType(),
                device.getStateValue(),
                device.getIsOnline(),
                device.getLastUpdated()
        );
    }
}
