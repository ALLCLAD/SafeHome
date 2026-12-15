import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import 'safe_home_logo.dart';

/// Bandeau supérieur commun aux écrans principaux : logo à gauche,
/// actions à droite, filet de séparation en bas.
class SafeHomeHeader extends StatelessWidget {
  const SafeHomeHeader({
    super.key,
    this.subtitle,
    this.actions = const [],
    this.leading,
  });

  final String? subtitle;
  final List<Widget> actions;

  /// Remplace le logo (ex. bouton retour sur un écran de détail).
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.scaffoldBackground,
        border: Border(
          bottom: BorderSide(
            color: AppColors.outlineVariant.withValues(alpha: 0.3),
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 10, 12, 10),
        child: Row(
          children: [
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: leading ?? SafeHomeLogo(subtitle: subtitle),
              ),
            ),
            ...actions,
          ],
        ),
      ),
    );
  }
}

/// Icône cloche avec le nombre d'alertes non traitées ([unreadCount]).
class NotificationBellButton extends StatelessWidget {
  const NotificationBellButton({
    super.key,
    required this.onPressed,
    this.unreadCount = 0,
  });

  final VoidCallback onPressed;

  /// Nombre affiché dans la pastille (masquée à 0, « 99+ » au-delà de 99).
  final int unreadCount;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      tooltip: switch (unreadCount) {
        0 => 'Notifications',
        1 => '1 alerte active',
        _ => '$unreadCount alertes actives',
      },
      icon: Badge(
        isLabelVisible: unreadCount > 0,
        label: Text(unreadCount > 99 ? '99+' : '$unreadCount'),
        backgroundColor: AppColors.error,
        child: const Icon(
          Icons.notifications_none_rounded,
          color: AppColors.onBackground,
          size: 26,
        ),
      ),
    );
  }
}
