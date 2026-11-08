package com.safehome.dto.response.auth;

import io.swagger.v3.oas.annotations.media.Schema;

/**
 * DTO représentant la réponse renvoyée suite à une authentification réussie.
 * Fournit le jeton JWT d'accès ainsi que le profil résumé de l'utilisateur connecté.
 * Implémenté sous forme de record Java pour garantir l'immutabilité des données de session.
 *
 * @param token Le jeton JWT signé généré par le serveur.
 * @param type Le type de jeton (par défaut "Bearer").
 * @param id L'identifiant unique de l'utilisateur en base de données.
 * @param email L'adresse email de l'utilisateur.
 * @param fullName Le nom complet de l'utilisateur.
 * @param role Le rôle unique assigné (ROLE_USER).
 */
@Schema(description = "Réponse d'authentification réussie avec jeton JWT")
public record AuthResponse(
        @Schema(description = "Jeton JWT signé")
        String token,

        @Schema(description = "Type de jeton d'autorisation", example = "Bearer")
        String type,

        @Schema(description = "Identifiant utilisateur")
        Long id,

        @Schema(description = "Adresse email de l'utilisateur")
        String email,

        @Schema(description = "Nom complet de l'utilisateur")
        String fullName,

        @Schema(description = "Rôle applicatif assigné")
        String role
) {
    public AuthResponse(String token, Long id, String email, String fullName, String role) {
        this(token, "Bearer", id, email, fullName, role);
    }
}
