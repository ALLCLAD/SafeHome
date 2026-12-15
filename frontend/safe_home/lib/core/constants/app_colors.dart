import 'package:flutter/material.dart';

/// Palette de couleurs SafeHome alignée sur la maquette
/// (`maquette_mobile/s_r_nit_connect_e/DESIGN.md`).
abstract final class AppColors {
  // Surfaces
  static const Color scaffoldBackground = Color(0xFFF8FAFC);
  static const Color background = Color(0xFFFAF8FF);
  static const Color surfaceLowest = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow = Color(0xFFF2F3FF);
  static const Color surfaceContainer = Color(0xFFEAEDFF);
  static const Color surfaceContainerHigh = Color(0xFFE2E7FF);

  // Marque
  static const Color primary = Color(0xFF002B82);
  static const Color primaryContainer = Color(0xFF25449A);
  static const Color primaryFixed = Color(0xFFDCE1FF);
  static const Color secondary = Color(0xFF006591);
  static const Color accent = Color(0xFF0EA5E9);
  static const Color tertiaryContainer = Color(0xFF005539);

  // Texte & contours
  static const Color onBackground = Color(0xFF131B2E);
  static const Color onSurfaceVariant = Color(0xFF444652);
  static const Color outline = Color(0xFF747683);
  static const Color outlineVariant = Color(0xFFC4C6D4);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color shadow = Color(0xFF0F172A);

  // Erreur (formulaires)
  static const Color error = Color(0xFFBA1A1A);
  static const Color errorContainer = Color(0xFFFFDAD6);

  // Sémantique d'état (badges)
  static const Color success = Color(0xFF10B981);
  static const Color successSurface = Color(0xFFECFDF5);
  static const Color onSuccessSurface = Color(0xFF065F46);

  static const Color warning = Color(0xFFF59E0B);
  static const Color warningSurface = Color(0xFFFFFBEB);
  static const Color onWarningSurface = Color(0xFF92400E);

  static const Color danger = Color(0xFFEF4444);
  static const Color dangerSurface = Color(0xFFFEF2F2);
  static const Color onDangerSurface = Color(0xFF991B1B);
}
