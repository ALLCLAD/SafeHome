import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../providers/auth_notifier.dart';
import '../providers/auth_state.dart';
import '../widgets/auth_header.dart';
import '../widgets/auth_trust_footer.dart';
import '../widgets/login_form_card.dart';

/// Écran de connexion SafeHome.
///
/// Relie le formulaire à [AuthNotifier] ; la navigation après succès est
/// gérée par le `redirect` du routeur et les erreurs sont affichées par
/// `SafeHomeApp` (y compris « session expirée » survenue hors de cet écran).
class LoginScreen extends ConsumerWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLoading = ref.watch(
      authNotifierProvider.select((state) => state is Authenticating),
    );

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 390),
              child: Column(
                children: [
                  const AuthHeader(),
                  const SizedBox(height: 24),
                  LoginFormCard(
                    isLoading: isLoading,
                    onSubmit: (submission) => ref
                        .read(authNotifierProvider.notifier)
                        .login(
                          email: submission.email,
                          password: submission.password,
                          rememberMe: submission.rememberMe,
                        ),
                  ),
                  const SizedBox(height: 24),
                  const AuthTrustFooter(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
