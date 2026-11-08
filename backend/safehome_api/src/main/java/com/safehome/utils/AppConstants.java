package com.safehome.utils;

import lombok.AccessLevel;
import lombok.NoArgsConstructor;

/**
 * Constantes transversales pour l'application SafeHome.
 */
@NoArgsConstructor(access = AccessLevel.PRIVATE)
public final class AppConstants {

    // Rôles
    public static final String ROLE_ADMIN = "ADMIN";
    public static final String ROLE_RESIDENT = "RESIDENT";

    // Format Date / Heure par défaut
    public static final String DEFAULT_DATE_TIME_FORMAT = "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'";

    // Messages standards
    public static final String MSG_OPERATION_SUCCESS = "Opération effectuée avec succès";
    public static final String MSG_DEVICE_UPDATED = "Équipement mis à jour avec succès";
    public static final String MSG_SCENARIO_TRIGGERED = "Scénario exécuté avec succès";
    public static final String MSG_ALERT_TRIGGERED = "Alerte déclenchée";
    public static final String MSG_ALERT_RESOLVED = "Alerte résolue avec succès";
}
