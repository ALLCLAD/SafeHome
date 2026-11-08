package com.safehome.controller;

import com.safehome.dto.request.device.DeviceCommandRequest;
import com.safehome.dto.response.device.DeviceResponse;
import com.safehome.model.enums.DeviceType;
import com.safehome.model.enums.ZoneType;
import com.safehome.service.DeviceService;
import com.safehome.utils.AppConstants;
import com.safehome.utils.SecurityUtils;
import com.safehome.wrappers.ApiResponse;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * Contrôleur REST pour la gestion et le pilotage des équipements de la maison (Écran 1 du cahier des charges).
 * Fournit la liste des appareils par zone ou type, et permet d'exécuter des commandes d'actionneurs.
 */
@RestController
@RequestMapping("/api/devices")
@RequiredArgsConstructor
@Tag(name = "Équipements Domotiques", description = "Consultation et pilotage des actionneurs/capteurs")
public class DeviceController {

    private final DeviceService deviceService;

    /**
     * Récupère l'ensemble des équipements de la maison avec leur état actuel.
     */
    @GetMapping
    @Operation(summary = "Lister tous les équipements de la maison")
    public ResponseEntity<ApiResponse<List<DeviceResponse>>> getAllDevices() {
        List<DeviceResponse> devices = deviceService.getAllDevices();
        return ResponseEntity.ok(ApiResponse.ok(devices));
    }

    /**
     * Filtre les équipements par zone (SALON, CUISINE, CHAMBRE, GARAGE).
     */
    @GetMapping("/zone/{zone}")
    @Operation(summary = "Lister les équipements d'une zone géographique spécifique")
    public ResponseEntity<ApiResponse<List<DeviceResponse>>> getDevicesByZone(@PathVariable ZoneType zone) {
        List<DeviceResponse> devices = deviceService.getDevicesByZone(zone);
        return ResponseEntity.ok(ApiResponse.ok(devices));
    }

    /**
     * Filtre les équipements par type matériel (LIGHT, LOCK, PIR, etc.).
     */
    @GetMapping("/type/{type}")
    @Operation(summary = "Lister les équipements selon leur type matériel")
    public ResponseEntity<ApiResponse<List<DeviceResponse>>> getDevicesByType(@PathVariable DeviceType type) {
        List<DeviceResponse> devices = deviceService.getDevicesByType(type);
        return ResponseEntity.ok(ApiResponse.ok(devices));
    }

    /**
     * Récupère le détail d'un équipement à partir de son identifiant numérique.
     */
    @GetMapping("/{id}")
    @Operation(summary = "Obtenir le détail d'un équipement par son ID")
    public ResponseEntity<ApiResponse<DeviceResponse>> getDeviceById(@PathVariable Long id) {
        DeviceResponse device = deviceService.getDeviceById(id);
        return ResponseEntity.ok(ApiResponse.ok(device));
    }

    /**
     * Transmet un ordre de commande à un équipement actionneur.
     */
    @PostMapping("/{id}/command")
    @Operation(summary = "Envoyer une commande d'action à un équipement")
    public ResponseEntity<ApiResponse<DeviceResponse>> sendCommand(
            @PathVariable Long id,
            @Valid @RequestBody DeviceCommandRequest request,
            Authentication authentication) {

        String userEmail = SecurityUtils.extractUserEmail(authentication);
        DeviceResponse updatedDevice = deviceService.sendCommand(id, request, userEmail);
        return ResponseEntity.ok(ApiResponse.ok(AppConstants.MSG_DEVICE_UPDATED, updatedDevice));
    }
}
