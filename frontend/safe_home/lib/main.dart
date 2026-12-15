import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';

void main() {
  runApp(
    ProviderScope(
      // Pas de nouvelle tentative automatique : les écrans proposent
      // « Réessayer » et le rafraîchissement par glissement.
      retry: (retryCount, error) => null,
      child: const SafeHomeApp(),
    ),
  );
}
