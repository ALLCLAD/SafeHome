import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/primary_action_button.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/safe_text_field.dart';

/// Données saisies dans le formulaire de connexion.
typedef LoginSubmission = ({String email, String password, bool rememberMe});

/// Carte du formulaire de connexion.
///
/// Ne gère que l'état d'interface (saisie, validation, visibilité du mot de
/// passe) ; la soumission est déléguée au parent via [onSubmit].
class LoginFormCard extends StatefulWidget {
  const LoginFormCard({super.key, this.onSubmit, this.isLoading = false});

  final ValueChanged<LoginSubmission>? onSubmit;
  final bool isLoading;

  @override
  State<LoginFormCard> createState() => _LoginFormCardState();
}

class _LoginFormCardState extends State<LoginFormCard> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _rememberMe = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    widget.onSubmit?.call((
      email: _emailController.text.trim(),
      password: _passwordController.text,
      rememberMe: _rememberMe,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surfaceLowest,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.outlineVariant.withValues(alpha: 0.3),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow.withValues(alpha: 0.05),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SafeTextField(
                label: 'Adresse email',
                hintText: 'nom@exemple.fr',
                prefixIcon: Icons.mail_outline,
                controller: _emailController,
                validator: Validators.email,
                enabled: !widget.isLoading,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
              ),
              const SizedBox(height: 16),
              SafeTextField(
                label: 'Mot de passe',
                hintText: '••••••••',
                prefixIcon: Icons.lock_outline,
                controller: _passwordController,
                validator: Validators.password,
                enabled: !widget.isLoading,
                obscureText: _obscurePassword,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.password],
                onFieldSubmitted: (_) => _submit(),
                suffixIcon: _obscurePassword
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                suffixTooltip: _obscurePassword
                    ? 'Afficher le mot de passe'
                    : 'Masquer le mot de passe',
                onSuffixTap: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
              ),
              const SizedBox(height: 12),
              _LoginOptionsRow(
                rememberMe: _rememberMe,
                onRememberMeChanged: (value) =>
                    setState(() => _rememberMe = value),
              ),
              const SizedBox(height: 16),
              PrimaryActionButton(
                label: 'Se connecter',
                icon: Icons.arrow_forward,
                isLoading: widget.isLoading,
                onPressed: _submit,
              ),
              const SizedBox(height: 20),
              const _BiometricDivider(),
              const SizedBox(height: 20),
              const _BiometricLoginButton(),
            ],
          ),
        ),
      ),
    );
  }
}

class _LoginOptionsRow extends StatelessWidget {
  const _LoginOptionsRow({
    required this.rememberMe,
    required this.onRememberMeChanged,
  });

  final bool rememberMe;
  final ValueChanged<bool> onRememberMeChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Checkbox(
          value: rememberMe,
          onChanged: (value) => onRememberMeChanged(value ?? false),
        ),
        const Expanded(
          child: Text(
            'Se souvenir de moi',
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12, color: AppColors.onSurfaceVariant),
          ),
        ),
        Flexible(
          child: TextButton(
            onPressed: () {},
            child: const Text(
              'Mot de passe oublié ?',
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _BiometricDivider extends StatelessWidget {
  const _BiometricDivider();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Divider(
            color: AppColors.outlineVariant.withValues(alpha: 0.35),
          ),
        ),
        const Flexible(
          flex: 3,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              'OU DÉVERROUILLAGE RAPIDE',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.8,
                color: AppColors.outline,
              ),
            ),
          ),
        ),
        Expanded(
          child: Divider(
            color: AppColors.outlineVariant.withValues(alpha: 0.35),
          ),
        ),
      ],
    );
  }
}

class _BiometricLoginButton extends StatelessWidget {
  const _BiometricLoginButton();

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: () {},
      style: OutlinedButton.styleFrom(
        backgroundColor: AppColors.surfaceContainerLow,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        side: BorderSide(
          color: AppColors.outlineVariant.withValues(alpha: 0.3),
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: const BoxDecoration(
              color: AppColors.surfaceLowest,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.fingerprint,
              size: 22,
              color: AppColors.primaryContainer,
            ),
          ),
          const SizedBox(width: 12),
          const Flexible(
            child: Text(
              'Se connecter avec Face ID',
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.onBackground,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
