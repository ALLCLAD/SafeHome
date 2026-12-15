import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Rafraîchit périodiquement un provider tant qu'il est écouté.
///
/// Quand plus aucun écran ne l'écoute, le minuteur est suspendu
/// (`onCancel`) puis relancé à la reprise (`onResume`), avec un
/// rafraîchissement immédiat.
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
