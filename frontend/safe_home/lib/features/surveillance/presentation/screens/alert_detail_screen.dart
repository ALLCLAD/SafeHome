import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_loader.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/feedback_state.dart';
import '../../../../core/widgets/safe_home_header.dart';
import '../../domain/entities/alert.dart';
import '../providers/alerts_notifier.dart';
import '../widgets/alert_details_sheet.dart';

/// Écran de détail d'une alerte, cible des notifications (push ou centre
/// de notifications).
class AlertDetailScreen extends ConsumerStatefulWidget {
  const AlertDetailScreen({super.key, required this.alertId});

  final int alertId;

  @override
  ConsumerState<AlertDetailScreen> createState() => _AlertDetailScreenState();
}

class _AlertDetailScreenState extends ConsumerState<AlertDetailScreen> {
  /// Une notification peut arriver avant que la liste ne contienne
  /// l'alerte : un seul rechargement est tenté avant « introuvable ».
  bool _refreshRequested = false;
  bool _refreshing = false;

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.alerts);
    }
  }

  Alert? _find(List<Alert> alerts) {
    for (final alert in alerts) {
      if (alert.id == widget.alertId) return alert;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final alerts = ref.watch(alertsNotifierProvider);
    final notifier = ref.read(alertsNotifierProvider.notifier);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            SafeHomeHeader(
              leading: TextButton.icon(
                onPressed: _back,
                icon: const Icon(Icons.arrow_back_ios_new, size: 18),
                label: Text('Alertes', style: AppTextStyles.labelLg),
              ),
            ),
            Expanded(
              child: AsyncValueView(
                value: alerts,
                onRetry: notifier.refresh,
                errorTitle: 'Alerte indisponible',
                data: (list) {
                  final alert = _find(list);
                  if (alert != null) {
                    return SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
                      child: AlertDetailsPanel(alert: alert),
                    );
                  }
                  if (!_refreshRequested) {
                    _refreshRequested = _refreshing = true;
                    WidgetsBinding.instance.addPostFrameCallback(
                      (_) => notifier.refresh(silent: true).whenComplete(() {
                        if (mounted) setState(() => _refreshing = false);
                      }),
                    );
                  }
                  if (_refreshing) return const Center(child: AppLoader());
                  return FeedbackState.empty(
                    icon: Icons.search_off_rounded,
                    title: 'Alerte introuvable',
                    message: 'Cette alerte n\'existe plus.',
                    actionLabel: 'Voir toutes les alertes',
                    onAction: () => context.go(AppRoutes.alerts),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
