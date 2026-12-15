import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../constants/app_colors.dart';
import '../widgets/app_navigation_bar.dart';

/// Coque des écrans principaux : contenu de l'onglet courant + barre de
/// navigation. Chaque onglet conserve sa pile et son état.
class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  static const List<AppNavigationItem> items = [
    AppNavigationItem(
      label: 'Accueil',
      icon: Icons.home_outlined,
      selectedIcon: Icons.home_rounded,
    ),
    AppNavigationItem(
      label: 'Sécurité',
      icon: Icons.shield_outlined,
      selectedIcon: Icons.shield,
    ),
    AppNavigationItem(
      label: 'Routines',
      icon: Icons.bolt_outlined,
      selectedIcon: Icons.bolt,
    ),
    AppNavigationItem(
      label: 'Profil',
      icon: Icons.person_outline,
      selectedIcon: Icons.person,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    // Volontairement pas de Scaffold ici : les snackbars s'affichent dans
    // le Scaffold de l'onglet visible, qui décale alors son bouton flottant
    // au lieu de le recouvrir.
    return Material(
      color: AppColors.scaffoldBackground,
      child: Column(
        children: [
          Expanded(
            child: MediaQuery.removePadding(
              context: context,
              removeBottom: true,
              child: navigationShell,
            ),
          ),
          AppNavigationBar(
            items: items,
            currentIndex: navigationShell.currentIndex,
            // Un second appui sur l'onglet actif revient à sa racine.
            onSelected: (index) => navigationShell.goBranch(
              index,
              initialLocation: index == navigationShell.currentIndex,
            ),
          ),
        ],
      ),
    );
  }
}
