package com.safehome.utils;

import com.safehome.model.enums.DeviceType;
import tools.jackson.core.JacksonException;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.json.JsonMapper;
import tools.jackson.databind.node.ObjectNode;

import java.util.Objects;
import java.util.Optional;

/**
 * Outils de manipulation des états JSON des équipements (colonne state_value).
 *
 * Les clients (application mobile, maquette 3D, scénarios) n'envoient pas toujours
 * l'état complet : les commandes partielles sont fusionnées dans l'état courant
 * pour ne pas perdre les champs non concernés (luminosité, température mesurée...).
 */
public final class DeviceStateJson {

    private static final JsonMapper MAPPER = JsonMapper.builder().build();

    private DeviceStateJson() {
    }

    /**
     * Lit un état JSON objet. Accepte aussi un JSON doublement encodé ("{\"state\":\"ON\"}").
     */
    public static Optional<ObjectNode> parseObject(String raw) {
        if (raw == null || raw.isBlank()) {
            return Optional.empty();
        }
        try {
            JsonNode node = MAPPER.readTree(raw);
            if (node != null && node.isString() && node.asString().trim().startsWith("{")) {
                node = MAPPER.readTree(node.asString());
            }
            return node instanceof ObjectNode object ? Optional.of(object) : Optional.empty();
        } catch (JacksonException e) {
            return Optional.empty();
        }
    }

    /**
     * Fusionne une commande dans l'état courant. Une commande non JSON (ex: "ON")
     * est conservée telle quelle.
     */
    public static String merge(String currentState, String command) {
        Optional<ObjectNode> patch = parseObject(command);
        if (patch.isEmpty()) {
            return command;
        }
        ObjectNode merged = parseObject(currentState).orElseGet(MAPPER::createObjectNode);
        merged.setAll(patch.get());
        return MAPPER.writeValueAsString(merged);
    }

    /** Sérialise un nœud JSON. */
    public static String write(JsonNode node) {
        return MAPPER.writeValueAsString(node);
    }

    /**
     * Indique si un statut remonté par la maquette correspond à la dernière commande envoyée.
     * Sert à écarter les échos tardifs d'une commande précédente, qui remettraient
     * l'ancien état en base (interrupteur qui « se décoche »).
     */
    public static boolean statusMatchesCommand(DeviceType type, String command, String status) {
        Optional<ObjectNode> cmd = parseObject(command);
        Optional<ObjectNode> st = parseObject(status);
        if (cmd.isEmpty() || st.isEmpty()) {
            return true;
        }
        ObjectNode c = cmd.get();
        ObjectNode s = st.get();
        return switch (type) {
            case LIGHT -> sameText(c, s, "state") && sameNumber(c, s, "brightness");
            case LOCK -> lockMatches(c, s);
            case SHUTTER -> sameNumber(c, s, "position");
            case THERMOSTAT -> sameNumber(c, s, "target_temp");
            default -> true;
        };
    }

    private static boolean lockMatches(ObjectNode command, ObjectNode status) {
        String wanted = text(command, "state");
        if (wanted == null) {
            return !command.has("open") || Objects.equals(bool(command, "open"), bool(status, "open"));
        }
        return switch (wanted) {
            case "OPEN", "OPENED" -> Boolean.TRUE.equals(bool(status, "open"));
            case "CLOSED", "CLOSE" -> Boolean.FALSE.equals(bool(status, "open"));
            default -> wanted.equals(text(status, "state"));
        };
    }

    /** Champ absent de la commande : pas de contrainte. */
    private static boolean sameText(ObjectNode command, ObjectNode status, String field) {
        String wanted = text(command, field);
        return wanted == null || wanted.equals(text(status, field));
    }

    private static boolean sameNumber(ObjectNode command, ObjectNode status, String field) {
        JsonNode wanted = command.get(field);
        if (wanted == null || !wanted.isNumber()) {
            return true;
        }
        JsonNode actual = status.get(field);
        return actual != null && actual.isNumber()
                && Math.abs(actual.asDouble() - wanted.asDouble()) < 0.01;
    }

    private static String text(ObjectNode node, String field) {
        JsonNode value = node.get(field);
        return value != null && value.isString() ? value.asString().toUpperCase() : null;
    }

    private static Boolean bool(ObjectNode node, String field) {
        JsonNode value = node.get(field);
        return value != null && value.isBoolean() ? value.asBoolean() : null;
    }
}
