import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/safe_home_header.dart';
import '../providers/security_view_providers.dart';

/// Cloche d'en-tête : nombre d'alertes actives, ouvre le centre de
/// notifications.
class AlertBellButton extends ConsumerWidget {
  const AlertBellButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return NotificationBellButton(
      unreadCount: ref.watch(activeAlertCountProvider),
      onPressed: () => context.push(AppRoutes.notifications),
    );
  }
}
