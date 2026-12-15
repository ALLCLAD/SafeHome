package com.safehome.controller;

import com.safehome.dto.request.notification.PushTokenRequest;
import com.safehome.service.PushNotificationService;
import com.safehome.utils.SecurityUtils;
import com.safehome.wrappers.ApiResponse;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

/**
 * Abonnement des appareils mobiles aux notifications push (Firebase Cloud Messaging).
 */
@RestController
@RequestMapping("/api/notifications")
@RequiredArgsConstructor
@Tag(name = "Notifications", description = "Abonnement aux notifications push des alertes")
public class NotificationController {

    private final PushNotificationService pushNotificationService;

    @PostMapping("/tokens")
    @Operation(summary = "Enregistrer le jeton FCM de l'appareil")
    public ResponseEntity<ApiResponse<Boolean>> registerToken(
            @Valid @RequestBody PushTokenRequest request,
            Authentication authentication) {
        String userEmail = SecurityUtils.extractUserEmail(authentication);
        pushNotificationService.registerToken(request.token(), request.platform(), userEmail);
        return ResponseEntity.ok(ApiResponse.ok("Appareil abonné aux notifications",
                pushNotificationService.isEnabled()));
    }

    @DeleteMapping("/tokens")
    @Operation(summary = "Désabonner l'appareil (déconnexion)")
    public ResponseEntity<ApiResponse<Void>> unregisterToken(@Valid @RequestBody PushTokenRequest request) {
        pushNotificationService.unregisterToken(request.token());
        return ResponseEntity.ok(ApiResponse.ok("Appareil désabonné", null));
    }
}
