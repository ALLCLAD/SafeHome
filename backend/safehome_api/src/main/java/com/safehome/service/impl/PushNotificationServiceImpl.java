package com.safehome.service.impl;

import com.google.auth.oauth2.GoogleCredentials;
import com.google.firebase.FirebaseApp;
import com.google.firebase.FirebaseOptions;
import com.google.firebase.messaging.AndroidConfig;
import com.google.firebase.messaging.AndroidNotification;
import com.google.firebase.messaging.BatchResponse;
import com.google.firebase.messaging.FirebaseMessaging;
import com.google.firebase.messaging.FirebaseMessagingException;
import com.google.firebase.messaging.MessagingErrorCode;
import com.google.firebase.messaging.MulticastMessage;
import com.google.firebase.messaging.Notification;
import com.safehome.event.AlertCreatedEvent;
import com.safehome.model.PushToken;
import com.safehome.model.enums.AlertSeverity;
import com.safehome.repository.PushTokenRepository;
import com.safehome.service.PushNotificationService;
import jakarta.annotation.PostConstruct;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.scheduling.annotation.Async;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.event.TransactionPhase;
import org.springframework.transaction.event.TransactionalEventListener;

import java.io.ByteArrayInputStream;
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.Base64;
import java.util.List;

/**
 * Envoi des notifications push Firebase Cloud Messaging à chaque nouvelle alerte.
 * Sans la variable FIREBASE_CREDENTIALS, le service reste inactif sans bloquer l'API.
 */
@Service
@RequiredArgsConstructor
@Slf4j
public class PushNotificationServiceImpl implements PushNotificationService {

    // Limite FCM pour un envoi groupé
    private static final int BATCH_SIZE = 500;

    // Canal Android créé par l'application mobile pour les alertes
    private static final String ANDROID_CHANNEL_ID = "safehome_alerts";

    private final PushTokenRepository pushTokenRepository;

    @Value("${firebase.credentials:}")
    private String credentials;

    private FirebaseMessaging messaging;

    @PostConstruct
    void init() {
        if (credentials == null || credentials.isBlank()) {
            log.info("Notifications push désactivées (FIREBASE_CREDENTIALS non défini).");
            return;
        }
        try {
            String json = credentials.trim().startsWith("{")
                    ? credentials
                    : new String(Base64.getDecoder().decode(credentials.trim()), StandardCharsets.UTF_8);
            FirebaseOptions options = FirebaseOptions.builder()
                    .setCredentials(GoogleCredentials.fromStream(
                            new ByteArrayInputStream(json.getBytes(StandardCharsets.UTF_8))))
                    .build();
            FirebaseApp app = FirebaseApp.getApps().isEmpty()
                    ? FirebaseApp.initializeApp(options)
                    : FirebaseApp.getInstance();
            messaging = FirebaseMessaging.getInstance(app);
            log.info("Notifications push Firebase activées.");
        } catch (IOException | IllegalArgumentException e) {
            log.error("Configuration Firebase invalide, notifications push désactivées : {}", e.getMessage());
        }
    }

    @Override
    public boolean isEnabled() {
        return messaging != null;
    }

    @Override
    @Transactional
    public void registerToken(String token, String platform, String userEmail) {
        PushToken pushToken = pushTokenRepository.findByToken(token)
                .orElseGet(() -> PushToken.builder().token(token).build());
        pushToken.setUserEmail(userEmail);
        pushToken.setPlatform(platform);
        pushTokenRepository.save(pushToken);
    }

    @Override
    @Transactional
    public void unregisterToken(String token) {
        pushTokenRepository.deleteByToken(token);
    }

    /**
     * Après validation de l'alerte en base, notifie tous les appareils enregistrés.
     */
    @Async
    @TransactionalEventListener(phase = TransactionPhase.AFTER_COMMIT, fallbackExecution = true)
    public void onAlertCreated(AlertCreatedEvent event) {
        if (messaging == null) {
            return;
        }
        List<String> tokens = pushTokenRepository.findAll().stream().map(PushToken::getToken).toList();
        if (tokens.isEmpty()) {
            return;
        }

        boolean critical = event.severity() == AlertSeverity.CRITICAL;
        String title = critical ? "Alerte critique" : "Alerte SafeHome";
        String zone = event.zone() == null ? "" : event.zone().name();

        List<String> invalid = new ArrayList<>();
        for (int start = 0; start < tokens.size(); start += BATCH_SIZE) {
            List<String> batch = tokens.subList(start, Math.min(start + BATCH_SIZE, tokens.size()));
            MulticastMessage message = MulticastMessage.builder()
                    .addAllTokens(batch)
                    .setNotification(Notification.builder().setTitle(title).setBody(event.message()).build())
                    .putData("type", "ALERT")
                    .putData("alertId", String.valueOf(event.alertId()))
                    .putData("severity", event.severity().name())
                    .putData("zone", zone)
                    .setAndroidConfig(AndroidConfig.builder()
                            .setPriority(AndroidConfig.Priority.HIGH)
                            .setNotification(AndroidNotification.builder()
                                    .setChannelId(ANDROID_CHANNEL_ID)
                                    .build())
                            .build())
                    .build();
            try {
                BatchResponse response = messaging.sendEachForMulticast(message);
                for (int i = 0; i < response.getResponses().size(); i++) {
                    FirebaseMessagingException error = response.getResponses().get(i).getException();
                    if (error != null && (error.getMessagingErrorCode() == MessagingErrorCode.UNREGISTERED
                            || error.getMessagingErrorCode() == MessagingErrorCode.INVALID_ARGUMENT)) {
                        invalid.add(batch.get(i));
                    }
                }
                log.info("Notification push « {} » : {} envoyée(s), {} échec(s)",
                        event.message(), response.getSuccessCount(), response.getFailureCount());
            } catch (FirebaseMessagingException e) {
                log.error("Échec de l'envoi des notifications push : {}", e.getMessage());
            }
        }

        if (!invalid.isEmpty()) {
            pushTokenRepository.deleteByTokenIn(invalid);
            log.info("{} jeton(s) FCM expiré(s) supprimé(s)", invalid.size());
        }
    }
}
