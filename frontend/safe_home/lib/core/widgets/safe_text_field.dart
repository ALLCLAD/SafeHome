import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../constants/app_colors.dart';
import '../theme/app_text_styles.dart';

/// Champ de saisie libellé, compatible [Form] (styles issus du thème).
///
/// Le widget reste sans état : le parent possède le [controller] et décide
/// de [obscureText] ; [onSuffixTap] rend l'icône de suffixe cliquable
/// (ex. afficher / masquer le mot de passe).
class SafeTextField extends StatelessWidget {
  const SafeTextField({
    super.key,
    required this.label,
    this.hintText,
    this.prefixIcon,
    this.controller,
    this.validator,
    this.onChanged,
    this.onFieldSubmitted,
    this.suffixIcon,
    this.onSuffixTap,
    this.suffixTooltip,
    this.obscureText = false,
    this.enabled = true,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.focusNode,
    this.inputFormatters,
  });

  final String label;
  final String? hintText;
  final IconData? prefixIcon;
  final TextEditingController? controller;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onFieldSubmitted;
  final IconData? suffixIcon;
  final VoidCallback? onSuffixTap;

  /// Libellé d'accessibilité de l'icône de suffixe cliquable.
  final String? suffixTooltip;
  final bool obscureText;
  final bool enabled;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final FocusNode? focusNode;
  final List<TextInputFormatter>? inputFormatters;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.labelMd.copyWith(color: AppColors.onBackground),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          focusNode: focusNode,
          validator: validator,
          onChanged: onChanged,
          onFieldSubmitted: onFieldSubmitted,
          obscureText: obscureText,
          enabled: enabled,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          autofillHints: autofillHints,
          inputFormatters: inputFormatters,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          style: AppTextStyles.bodyMd.copyWith(color: AppColors.onBackground),
          decoration: InputDecoration(
            hintText: hintText,
            prefixIcon: prefixIcon == null ? null : Icon(prefixIcon, size: 20),
            suffixIcon: _buildSuffix(),
          ),
        ),
      ],
    );
  }

  Widget? _buildSuffix() {
    if (suffixIcon == null) return null;
    if (onSuffixTap == null) return Icon(suffixIcon, size: 21);
    return IconButton(
      onPressed: enabled ? onSuffixTap : null,
      tooltip: suffixTooltip,
      icon: Icon(suffixIcon, size: 21),
    );
  }
}
