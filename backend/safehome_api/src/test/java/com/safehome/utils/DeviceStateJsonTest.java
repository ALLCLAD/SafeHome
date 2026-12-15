package com.safehome.utils;

import com.safehome.model.enums.DeviceType;
import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

class DeviceStateJsonTest {

    @Test
    void mergeKeepsFieldsNotInCommand() {
        String merged = DeviceStateJson.merge(
                "{\"target_temp\":21.0,\"current_temp\":20.5,\"mode\":\"AUTO\"}",
                "{\"target_temp\":19.0,\"mode\":\"MANUAL\"}");
        assertEquals("{\"target_temp\":19.0,\"current_temp\":20.5,\"mode\":\"MANUAL\"}", merged);
    }

    @Test
    void mergeAcceptsDoubleEncodedAndRawCommands() {
        assertEquals("{\"state\":\"ON\",\"brightness\":80}",
                DeviceStateJson.merge("{\"state\":\"OFF\",\"brightness\":80}", "\"{\\\"state\\\":\\\"ON\\\"}\""));
        assertEquals("ON", DeviceStateJson.merge("{\"state\":\"OFF\"}", "ON"));
        assertEquals("{\"state\":\"ON\"}", DeviceStateJson.merge(null, "{\"state\":\"ON\"}"));
    }

    @Test
    void lateEchoOfPreviousLightCommandIsDetected() {
        String lastCommand = "{\"state\":\"OFF\",\"brightness\":100}";
        assertFalse(DeviceStateJson.statusMatchesCommand(DeviceType.LIGHT, lastCommand,
                "{\"state\":\"ON\",\"brightness\":100}"));
        assertTrue(DeviceStateJson.statusMatchesCommand(DeviceType.LIGHT, lastCommand,
                "{\"state\":\"OFF\",\"brightness\":100}"));
    }

    @Test
    void garageDoorStatusFromMaquetteMatchesOpenCommand() {
        String open = "{\"state\":\"OPEN\",\"open\":true}";
        assertTrue(DeviceStateJson.statusMatchesCommand(DeviceType.LOCK, open,
                "{\"state\":\"UNLOCKED\",\"open\":true}"));
        assertFalse(DeviceStateJson.statusMatchesCommand(DeviceType.LOCK, open,
                "{\"state\":\"LOCKED\",\"open\":false}"));
        assertTrue(DeviceStateJson.statusMatchesCommand(DeviceType.LOCK, "{\"state\":\"LOCKED\"}",
                "{\"state\":\"LOCKED\",\"open\":false}"));
    }

    @Test
    void thermostatAndShutterCompareNumbers() {
        assertTrue(DeviceStateJson.statusMatchesCommand(DeviceType.THERMOSTAT,
                "{\"target_temp\":19.0,\"mode\":\"MANUAL\"}",
                "{\"target_temp\":19,\"current_temp\":20.5,\"mode\":\"MANUAL\"}"));
        assertFalse(DeviceStateJson.statusMatchesCommand(DeviceType.SHUTTER,
                "{\"position\":0}", "{\"position\":100}"));
    }
}
