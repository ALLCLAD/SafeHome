package com.safehome.dto.request.auth;

import io.swagger.v3.oas.annotations.media.Schema;
import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;

/**
 * DTO représentant la requête de connexion d'un utilisateur à SafeHome.
 * Implémenté sous forme de record Java (immuable, concis et performant).
 *
 * @param email L'adresse email du compte utilisateur (doit être valide et non vide).
 * @param password Le mot de passe associé au compte utilisateur (non vide).
 */
@Schema(description = "Requête d'authentification utilisateur")
public record LoginRequest(
        @Schema(description = "Email de l'utilisateur", example = "admin@safehome.local")
        @NotBlank(message = "L'adresse email est requise")
        @Email(message = "Format d'email invalide")
        String email,

        @Schema(description = "Mot de passe de l'utilisateur", example = "Admin1234!")
        @NotBlank(message = "Le mot de passe est requis")
        String password
) {
}
