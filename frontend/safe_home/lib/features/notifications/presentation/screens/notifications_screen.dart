import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/feedback_state.dart';
import '../../../../core/widgets/safe_home_header.dart';
import '../../../surveillance/domain/entities/alert.dart';
import '../../../surveillance/presentation/providers/alerts_notifier.dart';
import '../widgets/notification_tile.dart';

/// Centre de notifications : historique des alertes envoyées (les mêmes
/// que les notifications push), de la plus récente à la plus ancienne.
/// Un appui ouvre l'écran correspondant (détail de l'alerte).
class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final alerts = ref.watch(alertsNotifierProvider);
    final notifier = ref.read(alertsNotifierProvider.notifier);

    void back() =>
        context.canPop() ? context.pop() : context.go(AppRoutes.dashboard);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            SafeHomeHeader(
              leading: TextButton.icon(
                onPressed: back,
                icon: const Icon(Icons.arrow_back_ios_new, size: 18),
                label: Text('Retour', style: AppTextStyles.labelLg),
              ),
              actions: [
                TextButton(
                  onPressed: () => context.go(AppRoutes.alerts),
                  child: const Text('Gérer les alertes'),
                ),
              ],
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: notifier.refresh,
                child: AsyncValueView(
                  value: alerts,
                  onRetry: notifier.refresh,
                  errorTitle: 'Notifications indisponibles',
                  loadingMessage: 'Chargement des notifications…',
                  data: (list) => _NotificationList(alerts: list),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotificationList extends StatelessWidget {
  const _NotificationList({required this.alerts});

  final List<Alert> alerts;

  @override
  Widget build(BuildContext context) {
    final sorted = [...alerts]
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    final unread = sorted.where((a) => a.isActive).length;

    final groups = <String, List<Alert>>{};
    for (final alert in sorted) {
      groups
          .putIfAbsent(DateFormatter.dayLabel(alert.timestamp), () => [])
          .add(alert);
    }

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      children: [
        Text(
          'Notifications',
          style: AppTextStyles.headlineXlMobile.copyWith(
            color: AppColors.onBackground,
          ),
        ),
        Text(
          switch (unread) {
            0 => 'Tout est sous contrôle',
            1 => '1 alerte en cours',
            _ => '$unread alertes en cours',
          },
          style: AppTextStyles.bodyMd.copyWith(
            color: unread > 0 ? AppColors.error : AppColors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        if (sorted.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 24),
            child: FeedbackState.empty(
              icon: Icons.notifications_off_outlined,
              title: 'Aucune notification',
              message: 'Les alertes de la maison s\'afficheront ici.',
            ),
          ),
        for (final MapEntry(key: day, value: dayAlerts) in groups.entries) ...[
          Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 10),
            child: Text(
              day.toUpperCase(),
              style: AppTextStyles.labelSm.copyWith(
                color: AppColors.onSurfaceVariant,
                letterSpacing: 0.8,
              ),
            ),
          ),
          for (final alert in dayAlerts) ...[
            NotificationTile(
              alert: alert,
              onTap: () => context.go(AppRoutes.alertDetail(alert.id)),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ],
    );
  }
}
