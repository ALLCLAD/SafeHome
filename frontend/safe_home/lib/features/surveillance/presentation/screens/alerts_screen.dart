import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/confirm_dialog.dart';
import '../../../../core/widgets/feedback_state.dart';
import '../../../../core/widgets/safe_home_header.dart';
import '../../domain/entities/alert.dart';
import '../providers/alert_filter.dart';
import '../providers/alerts_notifier.dart';
import '../widgets/activity_log_tile.dart';
import '../widgets/alert_details_sheet.dart';

/// Gestion des alertes : filtres, regroupement par jour, détail,
/// résolution unitaire ou globale.
class AlertsScreen extends ConsumerWidget {
  const AlertsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final alerts = ref.watch(alertsNotifierProvider);
    final filter = ref.watch(alertFilterProvider);
    final notifier = ref.read(alertsNotifierProvider.notifier);
    final all = alerts.valueOrNull ?? const <Alert>[];
    final activeCount = all.where((a) => a.isActive).length;

    Future<void> confirmResolveAll() async {
      final confirmed = await showConfirmDialog(
        context,
        title: 'Tout résoudre',
        message: activeCount == 1
            ? 'L\'alerte en cours sera marquée comme résolue et les capteurs '
                  'concernés remis au repos.'
            : 'Les $activeCount alertes en cours seront marquées comme '
                  'résolues et les capteurs concernés remis au repos.',
        confirmLabel: 'Tout résoudre',
      );
      if (confirmed) await notifier.resolveAll();
    }

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            SafeHomeHeader(
              leading: TextButton.icon(
                onPressed: () => context.go(AppRoutes.surveillance),
                icon: const Icon(Icons.arrow_back_ios_new, size: 18),
                label: Text('Sécurité', style: AppTextStyles.labelLg),
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: notifier.refresh,
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                      sliver: SliverToBoxAdapter(
                        child: _AlertsHeader(
                          activeCount: activeCount,
                          onResolveAll: activeCount > 0
                              ? confirmResolveAll
                              : null,
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                      sliver: SliverToBoxAdapter(
                        child: _FilterBar(
                          selected: filter,
                          counts: {
                            for (final f in AlertFilter.values)
                              f: all.where(f.accepts).length,
                          },
                          onSelected: (f) =>
                              ref.read(alertFilterProvider.notifier).state = f,
                        ),
                      ),
                    ),
                    if (alerts.hasValue)
                      ..._groupedList(context, all.where(filter.accepts))
                    else
                      SliverToBoxAdapter(
                        child: AsyncValueView(
                          value: alerts,
                          onRetry: notifier.refresh,
                          errorTitle: 'Alertes indisponibles',
                          data: (_) => const SizedBox.shrink(),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Une section par jour, de la plus récente à la plus ancienne.
  List<Widget> _groupedList(BuildContext context, Iterable<Alert> alerts) {
    if (alerts.isEmpty) {
      return const [
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.only(top: 24),
            child: FeedbackState.empty(
              icon: Icons.verified_user_outlined,
              title: 'Aucune alerte',
              message: 'Rien à signaler pour ce filtre.',
            ),
          ),
        ),
      ];
    }

    final groups = <String, List<Alert>>{};
    for (final alert in alerts) {
      groups
          .putIfAbsent(DateFormatter.dayLabel(alert.timestamp), () => [])
          .add(alert);
    }

    return [
      for (final MapEntry(key: day, value: dayAlerts) in groups.entries)
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
          sliver: SliverList.list(
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 10, top: 4),
                child: Text(
                  day.toUpperCase(),
                  style: AppTextStyles.labelSm.copyWith(
                    color: AppColors.onSurfaceVariant,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              for (final alert in dayAlerts) ...[
                _AlertEntry(alert: alert),
                const SizedBox(height: 10),
              ],
            ],
          ),
        ),
      const SliverToBoxAdapter(child: SizedBox(height: 24)),
    ];
  }
}

class _AlertEntry extends ConsumerWidget {
  const _AlertEntry({required this.alert});

  final Alert alert;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ActivityLogTile(
      alert: alert,
      onTap: () => showAlertDetailsSheet(context, alert),
      onResolve: () => ref.read(alertsNotifierProvider.notifier).resolve(alert),
    );
  }
}

class _AlertsHeader extends StatelessWidget {
  const _AlertsHeader({required this.activeCount, required this.onResolveAll});

  final int activeCount;
  final VoidCallback? onResolveAll;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Alertes',
                style: AppTextStyles.headlineXlMobile.copyWith(
                  color: AppColors.onBackground,
                ),
              ),
              Text(
                switch (activeCount) {
                  0 => 'Aucune alerte en cours',
                  1 => '1 alerte en cours',
                  _ => '$activeCount alertes en cours',
                },
                style: AppTextStyles.bodyMd.copyWith(
                  color: activeCount > 0
                      ? AppColors.error
                      : AppColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        if (onResolveAll != null)
          TextButton.icon(
            onPressed: onResolveAll,
            icon: const Icon(Icons.done_all),
            label: const Text('Tout résoudre'),
          ),
      ],
    );
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({
    required this.selected,
    required this.counts,
    required this.onSelected,
  });

  final AlertFilter selected;
  final Map<AlertFilter, int> counts;
  final ValueChanged<AlertFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final filter in AlertFilter.values)
          ChoiceChip(
            label: Text('${filter.label} (${counts[filter] ?? 0})'),
            selected: filter == selected,
            onSelected: (_) => onSelected(filter),
          ),
      ],
    );
  }
}
