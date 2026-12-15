import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/icon_tile.dart';
import '../../../../core/widgets/safe_card.dart';
import '../../domain/entities/device.dart';
import 'device_visuals.dart';

/// Gabarit des tuiles d'équipement en demi-largeur : icône et indicateur
/// en haut, pièce et nom au milieu, action en bas.
class DeviceTileLayout extends StatelessWidget {
  const DeviceTileLayout({
    super.key,
    required this.device,
    required this.trailing,
    required this.footer,
  });

  final Device device;
  final Widget trailing;
  final Widget footer;

  @override
  Widget build(BuildContext context) {
    return SafeCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconTile(
                icon: device.icon,
                color: device.iconColor,
                background: device.iconBackground,
              ),
              const Spacer(),
              Flexible(child: trailing),
            ],
          ),
          const SizedBox(height: 20),
          const Spacer(),
          DeviceCaption(device: device),
          const SizedBox(height: 10),
          footer,
        ],
      ),
    );
  }
}

/// Pièce (et état hors ligne) au-dessus du nom de l'équipement.
class DeviceCaption extends StatelessWidget {
  const DeviceCaption({super.key, required this.device, this.nameStyle});

  final Device device;
  final TextStyle? nameStyle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          device.isOnline
              ? device.zone.label
              : '${device.zone.label} • Hors ligne',
          style: AppTextStyles.bodySm.copyWith(
            color: device.isOnline
                ? AppColors.onSurfaceVariant
                : AppColors.error,
          ),
        ),
        Text(
          device.name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style:
              nameStyle ??
              AppTextStyles.labelLg.copyWith(
                fontSize: 16,
                color: AppColors.onBackground,
              ),
        ),
      ],
    );
  }
}

/// Bouton tonal compact des tuiles (« Déverrouiller », flèches du volet…).
class DeviceActionButton extends StatelessWidget {
  const DeviceActionButton({
    super.key,
    required this.onPressed,
    this.label,
    this.icon,
    this.tooltip,
  });

  final VoidCallback? onPressed;
  final String? label;
  final IconData? icon;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final button = TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        backgroundColor: AppColors.surfaceContainerLow,
        foregroundColor: AppColors.primaryContainer,
        minimumSize: const Size.fromHeight(40),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        textStyle: AppTextStyles.labelLg,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (label != null)
            Flexible(child: Text(label!, overflow: TextOverflow.ellipsis)),
          if (label != null && icon != null) const SizedBox(width: 4),
          if (icon != null) Icon(icon, size: 20),
        ],
      ),
    );
    return tooltip == null ? button : Tooltip(message: tooltip, child: button);
  }
}
