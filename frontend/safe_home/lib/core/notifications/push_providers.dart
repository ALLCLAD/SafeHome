import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../network/dio_client.dart';
import 'push_notification_service.dart';

final pushNotificationServiceProvider = Provider<PushNotificationService>((
  ref,
) {
  final service = PushNotificationService(dio: ref.watch(dioProvider));
  ref.onDispose(service.dispose);
  return service;
});

/// État des notifications push, pour l'affichage.
final pushStatusProvider = Provider<PushStatus>((ref) {
  final status = ref.watch(pushNotificationServiceProvider).status;
  void update() => ref.state = status.value;
  status.addListener(update);
  ref.onDispose(() => status.removeListener(update));
  return status.value;
});
