import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/icon_tile.dart';
import '../../../../core/widgets/safe_card.dart';
import '../../domain/entities/device.dart';
import '../../domain/entities/device_command.dart';
import 'device_tile_layout.dart';
import 'device_visuals.dart';

/// Carte pleine largeur d'un éclairage : interrupteur + variateur.
class FeaturedLightCard extends StatelessWidget {
  const FeaturedLightCard({
    super.key,
    required this.device,
    required this.onCommand,
  });

  final Device device;
  final ValueChanged<DeviceCommand> onCommand;

  @override
  Widget build(BuildContext context) {
    return SafeCard(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
      child: Column(
        children: [
          Row(
            children: [
              IconTile(
                icon: device.icon,
                color: device.iconColor,
                background: device.iconBackground,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: DeviceCaption(
                  device: device,
                  nameStyle: AppTextStyles.headlineLg.copyWith(
                    color: AppColors.onBackground,
                  ),
                ),
              ),
              Switch(
                value: device.isOn,
                onChanged: (on) => onCommand(DeviceCommand.power(on: on)),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Text(
                'Luminosité',
                style: AppTextStyles.bodyMd.copyWith(
                  color: AppColors.onBackground,
                ),
              ),
              const Spacer(),
              Text(
                '${device.brightness}%',
                style: AppTextStyles.labelLg.copyWith(
                  color: AppColors.primaryContainer,
                ),
              ),
            ],
          ),
          _BrightnessSlider(device: device, onCommand: onCommand),
        ],
      ),
    );
  }
}

/// Variateur : la valeur suit le doigt localement et la commande n'est
/// envoyée qu'au relâchement.
class _BrightnessSlider extends StatefulWidget {
  const _BrightnessSlider({required this.device, required this.onCommand});

  final Device device;
  final ValueChanged<DeviceCommand> onCommand;

  @override
  State<_BrightnessSlider> createState() => _BrightnessSliderState();
}

class _BrightnessSliderState extends State<_BrightnessSlider> {
  double? _dragValue;

  @override
  Widget build(BuildContext context) {
    return SliderTheme(
      data: SliderTheme.of(context).copyWith(
        trackHeight: 12,
        activeTrackColor: AppColors.primaryContainer,
        inactiveTrackColor: AppColors.surfaceContainer,
        thumbColor: AppColors.surfaceLowest,
        overlayShape: SliderComponentShape.noOverlay,
        thumbShape: const RoundSliderThumbShape(
          enabledThumbRadius: 9,
          elevation: 2,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Slider(
          value: _dragValue ?? widget.device.brightness.toDouble(),
          max: 100,
          divisions: 20,
          semanticFormatterCallback: (value) => '${value.round()} %',
          onChanged: (value) => setState(() => _dragValue = value),
          onChangeEnd: (value) {
            setState(() => _dragValue = null);
            widget.onCommand(DeviceCommand.brightness(value.round()));
          },
        ),
      ),
    );
  }
}

/// Tuile demi-largeur d'un éclairage secondaire : interrupteur seul.
class LightTile extends StatelessWidget {
  const LightTile({super.key, required this.device, required this.onCommand});

  final Device device;
  final ValueChanged<DeviceCommand> onCommand;

  @override
  Widget build(BuildContext context) {
    return DeviceTileLayout(
      device: device,
      trailing: Switch(
        value: device.isOn,
        onChanged: (on) => onCommand(DeviceCommand.power(on: on)),
      ),
      footer: Text(
        device.isOn ? 'Allumé • ${device.brightness}%' : 'Éteint',
        style: AppTextStyles.bodyMd.copyWith(
          color: device.isOn ? AppColors.secondary : AppColors.outlineVariant,
        ),
      ),
    );
  }
}
