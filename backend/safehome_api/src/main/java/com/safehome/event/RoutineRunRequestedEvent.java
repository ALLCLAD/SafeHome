package com.safehome.event;

/**
 * Demande d'exécution manuelle d'une routine (endpoint POST /api/routines/{id}/run).
 */
public record RoutineRunRequestedEvent(Long routineId, String userEmail) {
}
