import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'realtime_event.dart';
import 'realtime_providers.dart';

/// Recharge un provider quand un évènement temps réel le concerne.
///
/// Les évènements arrivent souvent en rafale (ordre `/set` puis un `/status`
/// par maquette 3D ouverte) : un seul rechargement est fait après [debounce].
void refreshOnRealtime(
  Ref ref, {
  required bool Function(RealtimeEvent event) when,
  required void Function() refresh,
  Duration debounce = const Duration(milliseconds: 600),
}) {
  Timer? timer;
  ref.listen<AsyncValue<RealtimeEvent>>(realtimeEventsProvider, (_, next) {
    final event = next.valueOrNull;
    if (event == null || !when(event)) return;
    timer?.cancel();
    timer = Timer(debounce, refresh);
  });
  ref.onDispose(() => timer?.cancel());
}
