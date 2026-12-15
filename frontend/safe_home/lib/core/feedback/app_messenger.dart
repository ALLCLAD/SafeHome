import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Message ponctuel destiné à l'utilisateur (affiché en snackbar).
class AppMessage {
  const AppMessage(this.text, {this.isError = false});

  final String text;
  final bool isError;
}

/// Canal unique de retours utilisateur : les notifiers y publient le
/// résultat de leurs actions, `SafeHomeApp` l'affiche. Aucun widget n'a
/// ainsi à interpréter le résultat d'une opération métier.
class AppMessenger extends Notifier<AppMessage?> {
  @override
  AppMessage? build() => null;

  void info(String text) => state = AppMessage(text);

  void error(String text) => state = AppMessage(text, isError: true);
}

final appMessengerProvider = NotifierProvider<AppMessenger, AppMessage?>(
  AppMessenger.new,
);
