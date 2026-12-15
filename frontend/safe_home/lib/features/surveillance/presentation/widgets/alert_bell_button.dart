import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/widgets/safe_home_header.dart';
import '../providers/security_view_providers.dart';

/// Cloche d'en-tête : pastille rouge si une alerte est active, ouvre le
/// centre de sécurité.
class AlertBellButton extends ConsumerWidget {
  const AlertBellButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return NotificationBellButton(
      hasUnread: ref.watch(activeAlertCountProvider) > 0,
      onPressed: () => context.go(AppRoutes.surveillance),
    );
  }
}
