import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/notifications/push_notification_service.dart';
import '../../../../core/realtime/realtime_service.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/safe_card.dart';
import '../../../../core/widgets/status_badge.dart';

/// État des canaux de mise à jour : temps réel (MQTT) et notifications push.
class ConnectivityStatusCard extends StatelessWidget {
  const ConnectivityStatusCard({
    super.key,
    required this.realtime,
    required this.push,
  });

  final RealtimeStatus realtime;
  final PushStatus push;

  @override
  Widget build(BuildContext context) {
    return SafeCard(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
      child: Column(
        children: [
          _StatusRow(
            icon: Icons.bolt_outlined,
            title: 'Synchronisation temps réel',
            subtitle: 'Mises à jour instantanées (broker MQTT)',
            badge: switch (realtime) {
              RealtimeStatus.connected => ('Connectée', StatusTone.success),
              RealtimeStatus.connecting => ('Connexion…', StatusTone.warning),
              RealtimeStatus.offline => ('Hors ligne', StatusTone.danger),
            },
          ),
          const Divider(),
          _StatusRow(
            icon: Icons.notifications_active_outlined,
            title: 'Notifications push',
            subtitle: 'Alertes reçues même application fermée',
            badge: switch (push) {
              PushStatus.enabled => ('Actives', StatusTone.success),
              PushStatus.denied => ('Refusées', StatusTone.warning),
              PushStatus.unavailable => ('Non configurées', StatusTone.info),
            },
          ),
        ],
      ),
    );
  }
}

class _StatusRow extends StatelessWidget {
  const _StatusRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.badge,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final (String, StatusTone) badge;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primaryContainer),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.labelLg.copyWith(
                    color: AppColors.onBackground,
                  ),
                ),
                Text(
                  subtitle,
                  style: AppTextStyles.bodySm.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          StatusBadge(label: badge.$1, tone: badge.$2, showDot: false),
        ],
      ),
    );
  }
}
