package com.safehome.utils;

import lombok.AccessLevel;
import lombok.NoArgsConstructor;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;

/**
 * Utilitaires pour extraire les informations de sécurité et d'authentification.
 */
@NoArgsConstructor(access = AccessLevel.PRIVATE)
public final class SecurityUtils {

    public static final String ANONYMOUS_USER = "ANONYMOUS";

    /**
     * Récupère l'email/identifiant de l'utilisateur actuellement authentifié dans le SecurityContext.
     *
     * @return L'identifiant de l'utilisateur ou "ANONYMOUS" si non authentifié.
     */
    public static String getCurrentUserEmail() {
        Authentication authentication = SecurityContextHolder.getContext().getAuthentication();
        return extractUserEmail(authentication);
    }

    /**
     * Extrait l'email de l'objet {@link Authentication} passé en argument.
     *
     * @param authentication L'objet d'authentification Spring Security.
     * @return L'email de l'utilisateur ou "ANONYMOUS".
     */
    public static String extractUserEmail(Authentication authentication) {
        if (authentication == null || !authentication.isAuthenticated() || "anonymousUser".equals(authentication.getPrincipal())) {
            return ANONYMOUS_USER;
        }
        return authentication.getName();
    }
}
