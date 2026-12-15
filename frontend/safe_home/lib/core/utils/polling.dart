import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Rafraîchit périodiquement un provider tant qu'il est écouté.
///
/// Riverpod met en pause les abonnements des onglets non visibles
/// (`TickerMode`) : le minuteur est alors suspendu (`onCancel`) puis
/// relancé au retour sur l'écran (`onResume`), avec un rafraîchissement
/// immédiat.
void pollWhileListened(Ref ref, Duration interval, void Function() refresh) {
  Timer? timer;

  void start() {
    timer?.cancel();
    timer = Timer.periodic(interval, (_) => refresh());
  }

  void stop() {
    timer?.cancel();
    timer = null;
  }

  start();
  ref
    ..onCancel(stop)
    ..onResume(() {
      refresh();
      start();
    })
    ..onDispose(stop);
}
