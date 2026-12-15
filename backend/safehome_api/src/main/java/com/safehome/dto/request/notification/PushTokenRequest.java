package com.safehome.dto.request.notification;

import io.swagger.v3.oas.annotations.media.Schema;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

/**
 * Enregistrement du jeton FCM d'un appareil mobile.
 *
 * @param token Le jeton Firebase Cloud Messaging.
 * @param platform La plateforme (android, ios, web).
 */
public record PushTokenRequest(
        @NotBlank @Size(max = 512)
        @Schema(description = "Jeton Firebase Cloud Messaging")
        String token,

        @Schema(description = "Plateforme de l'appareil", example = "android")
        String platform
) {
}
