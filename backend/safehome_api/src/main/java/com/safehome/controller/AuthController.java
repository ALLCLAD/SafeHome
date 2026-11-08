package com.safehome.controller;

import com.safehome.dto.request.auth.LoginRequest;
import com.safehome.dto.response.auth.AuthResponse;
import com.safehome.service.AuthService;
import com.safehome.wrappers.ApiResponse;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

/**
 * Contrôleur REST dédié à l'authentification des utilisateurs (Écran 4 du cahier des charges).
 * Expose l'endpoint de connexion sécurisée (Login) retournant un token JWT encapsulé dans un ApiResponse.
 */
@RestController
@RequestMapping("/api/auth")
@RequiredArgsConstructor
@Tag(name = "Authentification", description = "Endpoints d'accès et d'émission de jeton JWT")
public class AuthController {

    private final AuthService authService;

    /**
     * Endpoint HTTP POST pour authentifier un utilisateur existant.
     * Accessible publiquement sans token préalable.
     */
    @PostMapping("/login")
    @Operation(summary = "Authentifier un utilisateur et obtenir un jeton JWT")
    public ResponseEntity<ApiResponse<AuthResponse>> login(@Valid @RequestBody LoginRequest request) {
        AuthResponse response = authService.login(request);
        return ResponseEntity.ok(ApiResponse.ok("Authentification réussie", response));
    }
}
