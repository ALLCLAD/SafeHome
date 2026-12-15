/// Entrée immuable du journal d'audit (accès, commandes, déclenchements).
class AuditEntry {
  const AuditEntry({
    required this.id,
    required this.actor,
    required this.action,
    required this.timestamp,
    this.target,
  });

  final int id;

  /// Auteur : email d'utilisateur ou acteur système (ex. `SYSTEM_SCHEDULED`).
  final String actor;

  /// Code d'action backend (ex. `CREATION_ROUTINE`, `COMMAND_LIGHT`).
  final String action;
  final String? target;
  final DateTime timestamp;

  bool get isSystem => !actor.contains('@');
}
