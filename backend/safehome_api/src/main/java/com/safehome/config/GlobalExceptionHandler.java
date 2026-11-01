package com.safehome.config;

import lombok.extern.slf4j.Slf4j;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.http.converter.HttpMessageNotReadableException;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;
import org.springframework.web.method.annotation.MethodArgumentTypeMismatchException;

import java.time.Instant;
import java.util.Map;
import java.util.NoSuchElementException;
import java.util.stream.Collectors;

/**
 * Traduit les exceptions en réponses HTTP explicites.
 * Sans ce gestionnaire, Spring redirige vers /error (route protégée) et toute erreur
 * apparaît comme un 403 trompeur dans Swagger et dans l'application Flutter.
 */
@RestControllerAdvice
@Slf4j
public class GlobalExceptionHandler {

    // Identifiant d'équipement, d'alerte ou de routine inexistant
    @ExceptionHandler(NoSuchElementException.class)
    public ResponseEntity<Map<String, Object>> notFound(NoSuchElementException e) {
        return body(HttpStatus.NOT_FOUND, e.getMessage());
    }

    // Champ obligatoire manquant ou vide (ex: "command")
    @ExceptionHandler(MethodArgumentNotValidException.class)
    public ResponseEntity<Map<String, Object>> invalid(MethodArgumentNotValidException e) {
        String details = e.getBindingResult().getFieldErrors().stream()
                .map(f -> f.getField() + " : " + f.getDefaultMessage())
                .collect(Collectors.joining(", "));
        return body(HttpStatus.BAD_REQUEST, details);
    }

    // Corps JSON illisible (guillemets manquants, virgule en trop...)
    @ExceptionHandler(HttpMessageNotReadableException.class)
    public ResponseEntity<Map<String, Object>> unreadable(HttpMessageNotReadableException e) {
        return body(HttpStatus.BAD_REQUEST, "Corps JSON invalide. Exemple attendu : {\"command\":\"OPEN\"}");
    }

    // Valeur d'URL incorrecte (ex: zone ou scénario inconnu)
    @ExceptionHandler(MethodArgumentTypeMismatchException.class)
    public ResponseEntity<Map<String, Object>> badParam(MethodArgumentTypeMismatchException e) {
        return body(HttpStatus.BAD_REQUEST, "Valeur invalide pour '" + e.getName() + "' : " + e.getValue());
    }

    private ResponseEntity<Map<String, Object>> body(HttpStatus status, String message) {
        log.warn("Requête rejetée ({}) : {}", status.value(), message);
        return ResponseEntity.status(status).body(Map.of(
                "status", status.value(),
                "error", status.getReasonPhrase(),
                "message", message == null ? "" : message,
                "timestamp", Instant.now().toString()
        ));
    }
}
