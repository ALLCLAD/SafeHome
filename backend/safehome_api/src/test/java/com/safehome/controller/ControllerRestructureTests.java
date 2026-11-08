package com.safehome.controller;

import com.safehome.dto.request.auth.LoginRequest;
import com.safehome.dto.request.device.DeviceCommandRequest;
import com.safehome.dto.response.auth.AuthResponse;
import com.safehome.dto.response.device.DeviceResponse;
import com.safehome.model.enums.DeviceType;
import com.safehome.model.enums.ZoneType;
import com.safehome.service.AuthService;
import com.safehome.service.DeviceService;
import com.safehome.wrappers.ApiResponse;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;

import java.time.LocalDateTime;
import java.util.List;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class ControllerRestructureTests {

    @Mock
    private AuthService authService;

    @Mock
    private DeviceService deviceService;

    @InjectMocks
    private AuthController authController;

    @InjectMocks
    private DeviceController deviceController;

    @Test
    @DisplayName("AuthController.login enveloppe correctement le résultat dans ApiResponse")
    void testAuthLoginReturnsApiResponse() {
        LoginRequest request = new LoginRequest("admin@safehome.local", "Admin1234!");
        AuthResponse authResponse = new AuthResponse("jwt.mock.token", 1L, "admin@safehome.local", "Admin", "ADMIN");

        when(authService.login(any(LoginRequest.class))).thenReturn(authResponse);

        ResponseEntity<ApiResponse<AuthResponse>> response = authController.login(request);

        assertNotNull(response);
        assertEquals(200, response.getStatusCode().value());
        assertTrue(response.getBody().isSuccess());
        assertEquals("Authentification réussie", response.getBody().getMessage());
        assertEquals("jwt.mock.token", response.getBody().getData().token());
        assertEquals("admin@safehome.local", response.getBody().getData().email());
    }

    @Test
    @DisplayName("DeviceController.getAllDevices retourne les données sous ApiResponse")
    void testGetDevicesReturnsApiResponse() {
        DeviceResponse device = new DeviceResponse(
                1L, "Lumière Salon", ZoneType.SALON, DeviceType.LIGHT, "{\"state\":\"ON\"}", true, LocalDateTime.now()
        );
        when(deviceService.getAllDevices()).thenReturn(List.of(device));

        ResponseEntity<ApiResponse<List<DeviceResponse>>> response = deviceController.getAllDevices();

        assertNotNull(response);
        assertEquals(200, response.getStatusCode().value());
        assertTrue(response.getBody().isSuccess());
        assertEquals(1, response.getBody().getData().size());
        assertEquals("Lumière Salon", response.getBody().getData().get(0).name());
    }

    @Test
    @DisplayName("DeviceController.sendCommand extrait l'authentification et encapsule la réponse")
    void testSendCommandReturnsApiResponse() {
        DeviceCommandRequest command = new DeviceCommandRequest("ON");
        DeviceResponse updated = new DeviceResponse(
                1L, "Lumière Salon", ZoneType.SALON, DeviceType.LIGHT, "{\"state\":\"ON\"}", true, LocalDateTime.now()
        );

        Authentication auth = mock(Authentication.class);
        when(auth.isAuthenticated()).thenReturn(true);
        when(auth.getPrincipal()).thenReturn("admin@safehome.local");
        when(auth.getName()).thenReturn("admin@safehome.local");

        when(deviceService.sendCommand(eq(1L), any(DeviceCommandRequest.class), eq("admin@safehome.local")))
                .thenReturn(updated);

        ResponseEntity<ApiResponse<DeviceResponse>> response = deviceController.sendCommand(1L, command, auth);

        assertNotNull(response);
        assertEquals(200, response.getStatusCode().value());
        assertTrue(response.getBody().isSuccess());
        assertEquals("{\"state\":\"ON\"}", response.getBody().getData().stateValue());
    }
}
