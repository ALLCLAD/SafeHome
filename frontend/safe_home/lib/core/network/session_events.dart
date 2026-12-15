import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Bus d'événements de session : découple la couche réseau (qui détecte
/// un 401) de la feature `auth` (qui réagit en déconnectant l'utilisateur).
class SessionEvents {
  final StreamController<void> _unauthorized =
      StreamController<void>.broadcast();

  Stream<void> get onUnauthorized => _unauthorized.stream;

  void notifyUnauthorized() {
    if (!_unauthorized.isClosed) _unauthorized.add(null);
  }

  void dispose() => _unauthorized.close();
}

final sessionEventsProvider = Provider<SessionEvents>((ref) {
  final events = SessionEvents();
  ref.onDispose(events.dispose);
  return events;
});
