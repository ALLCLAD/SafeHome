package com.safehome.service;

/**
 * Gestion des appareils abonnés aux notifications push.
 */
public interface PushNotificationService {

    void registerToken(String token, String platform, String userEmail);

    void unregisterToken(String token);

    /** Indique si Firebase est configuré (variable FIREBASE_CREDENTIALS). */
    boolean isEnabled();
}
