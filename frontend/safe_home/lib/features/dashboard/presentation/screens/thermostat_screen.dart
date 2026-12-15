import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_loader.dart';
import '../../../../core/widgets/feedback_state.dart';
import '../../../../core/widgets/primary_action_button.dart';
import '../../../../core/widgets/safe_card.dart';
import '../../../../core/widgets/safe_home_header.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../surveillance/presentation/widgets/alert_bell_button.dart';
import '../../domain/entities/device.dart';
import '../../domain/entities/device_command.dart';
import '../providers/dashboard_view_providers.dart';
import '../providers/devices_notifier.dart';
import '../widgets/temperature_stepper.dart';
import '../widgets/thermostat_dial.dart';
import '../widgets/thermostat_mode_selector.dart';

/// Réglage détaillé d'un thermostat (consigne, mode climatique).
class ThermostatScreen extends ConsumerWidget {
  const ThermostatScreen({super.key, required this.deviceId});

  final int deviceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final device = ref.watch(deviceByIdProvider(deviceId));
    final isLoading = ref.watch(devicesNotifierProvider).isLoading;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const SafeHomeHeader(actions: [AlertBellButton()]),
            Expanded(
              child: device != null
                  ? _ThermostatBody(device: device)
                  : isLoading
                  ? const AppLoader()
                  : FeedbackState.empty(
                      icon: Icons.thermostat,
                      title: 'Thermostat introuvable',
                      message: 'Cet équipement n\'est plus disponible.',
                      actionLabel: 'Retour à l\'accueil',
                      onAction: () => context.go(AppRoutes.dashboard),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ThermostatBody extends ConsumerWidget {
  const _ThermostatBody({required this.device});

  final Device device;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(devicesNotifierProvider.notifier);
    void send(DeviceCommand command) => notifier.sendCommand(device, command);

    final isOff = device.thermostatMode == ThermostatMode.off;
    final target = device.targetTemperature;
    final canDecrease = !isOff && target > Device.minTemperature;
    final canIncrease = !isOff && target < Device.maxTemperature;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      children: [
        _TitleCard(device: device),
        const SizedBox(height: 20),
        SafeCard(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
          child: Column(
            children: [
              if (device.currentTemperature case final current?)
                _CurrentTemperaturePill(temperature: current),
              const SizedBox(height: 16),
              ThermostatDial(
                target: target,
                min: Device.minTemperature,
                max: Device.maxTemperature,
                active: !isOff,
                statusLabel: isOff
                    ? 'Chauffage arrêté'
                    : device.isHeating
                    ? 'Chauffage actif'
                    : 'Température atteinte',
              ),
              const SizedBox(height: 16),
              TemperatureStepper(
                onDecrease: canDecrease
                    ? () => send(
                        DeviceCommand.targetTemperature(
                          target - TemperatureStepper.step,
                        ),
                      )
                    : null,
                onIncrease: canIncrease
                    ? () => send(
                        DeviceCommand.targetTemperature(
                          target + TemperatureStepper.step,
                        ),
                      )
                    : null,
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const SectionHeader(title: 'Mode climatique', uppercase: true),
        const SizedBox(height: 12),
        ThermostatModeSelector(
          selected: device.thermostatMode,
          onSelected: (mode) => send(DeviceCommand.thermostatMode(mode)),
        ),
        const SizedBox(height: 28),
        PrimaryActionButton(
          label: 'Programmer une plage horaire',
          icon: Icons.calendar_month_outlined,
          onPressed: () => context.go(AppRoutes.newRoutineFor(device.id)),
        ),
      ],
    );
  }
}

class _TitleCard extends StatelessWidget {
  const _TitleCard({required this.device});

  final Device device;

  @override
  Widget build(BuildContext context) {
    final isOff = device.thermostatMode == ThermostatMode.off;
    final (label, tone) = isOff
        ? ('Arrêté', StatusTone.info)
        : device.isHeating
        ? ('En chauffe', StatusTone.success)
        : ('Stable', StatusTone.info);

    return SafeCard(
      padding: const EdgeInsets.fromLTRB(8, 16, 16, 16),
      child: Row(
        children: [
          TextButton.icon(
            onPressed: () => context.go(AppRoutes.dashboard),
            icon: const Icon(Icons.arrow_back_ios_new, size: 18),
            label: Text(device.zone.label, style: AppTextStyles.labelLg),
          ),
          Expanded(
            child: Text(
              device.name,
              textAlign: TextAlign.center,
              style: AppTextStyles.headlineLg.copyWith(
                color: AppColors.onBackground,
              ),
            ),
          ),
          const SizedBox(width: 8),
          StatusBadge(label: label, tone: tone),
        ],
      ),
    );
  }
}

class _CurrentTemperaturePill extends StatelessWidget {
  const _CurrentTemperaturePill({required this.temperature});

  final double temperature;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.thermostat, size: 20, color: AppColors.secondary),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              'Actuelle : ${temperature.toStringAsFixed(1)}°C',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.labelLg.copyWith(
                color: AppColors.onBackground,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
