import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../network/dio_client.dart';
import 'realtime_event.dart';
import 'realtime_service.dart';

/// Service temps réel, démarré à la première écoute.
final realtimeServiceProvider = Provider<RealtimeService>((ref) {
  final service = RealtimeService(dio: ref.watch(dioProvider));
  service.start();
  ref.onDispose(service.dispose);
  return service;
});

/// Évènements de la maison (changements d'état, capteurs, alarme...).
final realtimeEventsProvider = StreamProvider<RealtimeEvent>(
  (ref) => ref.watch(realtimeServiceProvider).events,
);

/// État de la connexion temps réel, pour l'affichage.
final realtimeStatusProvider = Provider<RealtimeStatus>((ref) {
  final status = ref.watch(realtimeServiceProvider).status;
  void update() => ref.state = status.value;
  status.addListener(update);
  ref.onDispose(() => status.removeListener(update));
  return status.value;
});
