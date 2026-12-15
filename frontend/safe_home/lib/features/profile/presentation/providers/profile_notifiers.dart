import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/audit_entry.dart';
import '../../domain/entities/system_status.dart';
import 'profile_providers.dart';

/// État du serveur (latence, chiffrement), rechargeable à la demande.
class SystemStatusNotifier extends AsyncNotifier<SystemStatus> {
  @override
  Future<SystemStatus> build() => ref.watch(getSystemStatusUseCaseProvider)();

  /// Relance la mesure ; la dernière valeur reste affichée pendant l'appel
  /// et une éventuelle erreur est portée par l'état.
  Future<void> refresh() async {
    ref.invalidateSelf();
    try {
      await future;
    } on Object {
      // Erreur déjà exposée par `state`.
    }
  }
}

final systemStatusProvider =
    AsyncNotifierProvider<SystemStatusNotifier, SystemStatus>(
      SystemStatusNotifier.new,
    );

/// Journal d'audit complet. Libéré quand l'écran est quitté.
class AuditLogNotifier extends AutoDisposeAsyncNotifier<List<AuditEntry>> {
  @override
  Future<List<AuditEntry>> build() => ref.watch(getAuditLogUseCaseProvider)();

  Future<void> refresh() async {
    ref.invalidateSelf();
    try {
      await future;
    } on Object {
      // Erreur déjà exposée par `state`.
    }
  }
}

final auditLogProvider =
    AsyncNotifierProvider.autoDispose<AuditLogNotifier, List<AuditEntry>>(
      AuditLogNotifier.new,
    );
