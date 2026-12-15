import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/icon_tile.dart';
import '../../../../core/widgets/primary_action_button.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../dashboard/presentation/providers/zone_filter_notifier.dart';
import '../../domain/entities/alert.dart';
import '../providers/alerts_notifier.dart';
import 'alert_visuals.dart';

/// Ouvre la fiche détaillée d'une alerte.
Future<void> showAlertDetailsSheet(BuildContext context, Alert alert) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    // Hauteur adaptée au contenu (jusqu'au plein écran sur petit téléphone).
    isScrollControlled: true,
    backgroundColor: AppColors.surfaceLowest,
    builder: (_) => AlertDetailsSheet(alertId: alert.id, initial: alert),
  );
}

/// Fiche d'une alerte en feuille modale. Suit les mises à jour de la liste
/// (résolution depuis un autre appareil).
class AlertDetailsSheet extends ConsumerWidget {
  const AlertDetailsSheet({
    super.key,
    required this.alertId,
    required this.initial,
  });

  final int alertId;
  final Alert initial;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final alerts = ref.watch(alertsNotifierProvider).valueOrNull ?? const [];
    final alert = alerts.firstWhere(
      (a) => a.id == alertId,
      orElse: () => initial,
    );
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: AlertDetailsPanel(alert: alert, inSheet: true),
      ),
    );
  }
}

/// Détail d'une alerte : gravité, pièce, heure, état et actions. Partagé
/// par la feuille modale et l'écran de détail (ouvert depuis une
/// notification).
class AlertDetailsPanel extends ConsumerStatefulWidget {
  const AlertDetailsPanel({
    super.key,
    required this.alert,
    this.inSheet = false,
  });

  final Alert alert;

  /// Affiché dans une feuille modale, à fermer avant de naviguer.
  final bool inSheet;

  @override
  ConsumerState<AlertDetailsPanel> createState() => _AlertDetailsPanelState();
}

class _AlertDetailsPanelState extends ConsumerState<AlertDetailsPanel> {
  bool _resolving = false;

  Future<void> _resolve(Alert alert) async {
    setState(() => _resolving = true);
    await ref.read(alertsNotifierProvider.notifier).resolve(alert);
    if (mounted) setState(() => _resolving = false);
  }

  void _openRoom(Alert alert) {
    ref.read(zoneFilterProvider.notifier).select(alert.zone);
    if (widget.inSheet) Navigator.of(context).pop();
    context.go(AppRoutes.dashboard);
  }

  @override
  Widget build(BuildContext context) {
    final alert = widget.alert;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            IconTile(
              icon: alert.icon,
              color: alert.iconColor,
              background: alert.iconBackground,
              size: 52,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  StatusBadge(
                    label: alert.severityLabel,
                    tone: switch (alert.severity) {
                      AlertSeverity.critical => StatusTone.danger,
                      AlertSeverity.warning => StatusTone.warning,
                      AlertSeverity.info => StatusTone.info,
                    },
                  ),
                  StatusBadge(
                    label: alert.isResolved ? 'Résolue' : 'En cours',
                    tone: alert.isResolved
                        ? StatusTone.success
                        : StatusTone.warning,
                    showDot: false,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Text(
          alert.message,
          style: AppTextStyles.headlineLg.copyWith(
            color: AppColors.onBackground,
          ),
        ),
        const SizedBox(height: 14),
        _DetailRow(
          icon: Icons.schedule,
          text: DateFormatter.full(alert.timestamp),
        ),
        if (alert.zone != null)
          _DetailRow(
            icon: Icons.meeting_room_outlined,
            text: 'Pièce : ${alert.zone!.label}',
          ),
        _DetailRow(icon: Icons.tag, text: 'Alerte n°${alert.id}'),
        const SizedBox(height: 22),
        if (alert.isActive)
          PrimaryActionButton(
            label: 'Marquer comme résolue',
            icon: Icons.task_alt,
            isLoading: _resolving,
            onPressed: () => _resolve(alert),
          ),
        if (alert.zone != null) ...[
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _openRoom(alert),
              icon: const Icon(Icons.home_outlined),
              label: Text('Voir les équipements : ${alert.zone!.label}'),
            ),
          ),
        ],
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.onSurfaceVariant),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: AppTextStyles.bodyMd.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
