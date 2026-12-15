import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/app_loader.dart';
import '../widgets/auth_header.dart';

/// Écran affiché pendant la restauration de la session au démarrage.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AuthHeader(),
              SizedBox(height: 32),
              AppLoader(message: 'Vérification de votre session…'),
            ],
          ),
        ),
      ),
    );
  }
}
