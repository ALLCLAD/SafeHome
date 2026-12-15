import 'package:flutter_test/flutter_test.dart';
import 'package:safe_home/core/realtime/realtime_event.dart';

void main() {
  const prefix = 'safehome_charo_x789';

  RealtimeEvent? parse(String path) =>
      RealtimeEvent.fromTopic('$prefix/$path', prefix);

  test('état d\'un actionneur : rafraîchit les équipements seulement', () {
    final event = parse('home/garage/door/status')!;
    expect(event.kind, RealtimeEventKind.deviceState);
    expect(event.affectsDevices, isTrue);
    expect(event.affectsAlerts, isFalse);
    expect(parse('home/salon/light/set')!.kind, RealtimeEventKind.deviceState);
  });

  test('capteur ou alarme : rafraîchit aussi les alertes', () {
    expect(parse('home/cuisine/smoke/status')!.affectsAlerts, isTrue);
    expect(parse('home/sdb/water/set')!.kind, RealtimeEventKind.sensor);
    expect(parse('home/security/alarm')!.kind, RealtimeEventKind.alarm);
  });

  test('scénarios et routines', () {
    expect(parse('home/scenarios/active')!.kind, RealtimeEventKind.automation);
    expect(parse('home/routines/4/run')!.kind, RealtimeEventKind.automation);
  });

  test('topics ignorés : autre préfixe, synchronisation système', () {
    expect(RealtimeEvent.fromTopic('autre/home/salon/light/set', prefix), null);
    expect(parse('home/system/sync/status'), isNull);
    expect(parse('home/salon/light'), isNull);
  });
}
