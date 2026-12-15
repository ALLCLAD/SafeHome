import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/entities/alert.dart';
import '../providers/alerts_notifier.dart';
import 'alert_visuals.dart';

/// Affiche une bannière, quel que soit l'onglet, dès qu'une nouvelle alerte
/// active apparaît (capteur, simulation, urgence, autre appareil).
class NewAlertBannerListener extends ConsumerWidget {
  const NewAlertBannerListener({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen<AsyncValue<List<Alert>>>(alertsNotifierProvider, (
      previous,
      next,
    ) {
      // Premier chargement : rien de « nouveau » à signaler.
      final before = previous?.valueOrNull;
      final after = next.valueOrNull;
      if (before == null || after == null) return;

      final known = {for (final alert in before) alert.id};
      final fresh = [
        for (final alert in after)
          if (alert.isActive && !known.contains(alert.id)) alert,
      ];
      if (fresh.isEmpty) return;
      _showBanner(context, fresh);
    });
    return child;
  }

  void _showBanner(BuildContext context, List<Alert> fresh) {
    final messenger = ScaffoldMessenger.of(context);
    // La plus grave en premier.
    fresh.sort((a, b) => b.severity.index.compareTo(a.severity.index));
    final alert = fresh.first;
    final others = fresh.length - 1;

    messenger
      ..hideCurrentMaterialBanner()
      ..showMaterialBanner(
        MaterialBanner(
          backgroundColor: alert.severity == AlertSeverity.critical
              ? AppColors.dangerSurface
              : AppColors.warningSurface,
          leading: Icon(alert.icon, color: alert.iconColor),
          content: Text(
            others > 0
                ? '${alert.message}\n+ $others autre(s) alerte(s)'
                : alert.message,
            style: AppTextStyles.bodyMd.copyWith(
              color: AppColors.onBackground,
              fontWeight: FontWeight.w600,
            ),
          ),
          actions: [
            TextButton(
              onPressed: messenger.hideCurrentMaterialBanner,
              child: const Text('Ignorer'),
            ),
            TextButton(
              onPressed: () {
                messenger.hideCurrentMaterialBanner();
                context.go(AppRoutes.alerts);
              },
              child: const Text('Voir'),
            ),
          ],
        ),
      );
  }
}
