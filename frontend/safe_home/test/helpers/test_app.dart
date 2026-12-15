import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:safe_home/app.dart';
import 'package:safe_home/features/auth/presentation/providers/auth_providers.dart';
import 'package:safe_home/features/automations/presentation/providers/automations_providers.dart';
import 'package:safe_home/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:safe_home/features/profile/presentation/providers/profile_providers.dart';
import 'package:safe_home/features/surveillance/presentation/providers/surveillance_providers.dart';

import 'auth_fakes.dart';
import 'feature_fakes.dart';

/// Faux repositories injectés dans l'application de test.
class TestRepositories {
  TestRepositories({
    FakeAuthRepository? auth,
    FakeDeviceRepository? devices,
    FakeSecurityRepository? security,
    FakeAutomationRepository? automations,
    FakeProfileRepository? profile,
  }) : auth = auth ?? FakeAuthRepository(),
       devices = devices ?? FakeDeviceRepository(),
       security = security ?? FakeSecurityRepository(),
       automations = automations ?? FakeAutomationRepository(),
       profile = profile ?? FakeProfileRepository();

  final FakeAuthRepository auth;
  final FakeDeviceRepository devices;
  final FakeSecurityRepository security;
  final FakeAutomationRepository automations;
  final FakeProfileRepository profile;

  List<Override> get overrides => [
    authRepositoryProvider.overrideWithValue(auth),
    deviceRepositoryProvider.overrideWithValue(devices),
    securityRepositoryProvider.overrideWithValue(security),
    automationRepositoryProvider.overrideWithValue(automations),
    profileRepositoryProvider.overrideWithValue(profile),
  ];
}

/// Lance l'application complète sur un écran de téléphone (390×844 par
/// défaut).
Future<void> pumpSafeHomeApp(
  WidgetTester tester,
  TestRepositories repositories, {
  Size screenSize = const Size(390, 844),
}) async {
  tester.view
    ..physicalSize = screenSize
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      overrides: repositories.overrides,
      retry: (retryCount, error) => null,
      child: const SafeHomeApp(),
    ),
  );
  await tester.pumpAndSettle();
}
