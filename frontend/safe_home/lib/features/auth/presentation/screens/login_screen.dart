import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../widgets/auth_header.dart';
import '../widgets/auth_trust_footer.dart';
import '../widgets/login_form_card.dart';

/// Écran de connexion SafeHome (StatelessWidget).
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 390),
              child: const Column(
                children: [
                  AuthHeader(),
                  SizedBox(height: 24),
                  LoginFormCard(),
                  SizedBox(height: 24),
                  AuthTrustFooter(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
