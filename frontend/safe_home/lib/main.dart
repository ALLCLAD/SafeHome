import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';

void main() {
  final binding = WidgetsFlutterBinding.ensureInitialized();
  // Splash natif (configuré dans pubspec.yaml) conservé jusqu'à la fin de
  // la restauration de session : pas d'écran de démarrage Flutter.
  FlutterNativeSplash.preserve(widgetsBinding: binding);
  runApp(const ProviderScope(child: SafeHomeApp()));
}
