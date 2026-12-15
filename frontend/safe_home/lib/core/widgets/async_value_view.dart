import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../error/failures.dart';
import 'app_loader.dart';
import 'feedback_state.dart';

/// Affiche un [AsyncValue] : chargement, erreur (avec « Réessayer ») ou
/// données. Pendant un rafraîchissement, les dernières données restent
/// affichées.
class AsyncValueView<T> extends StatelessWidget {
  const AsyncValueView({
    super.key,
    required this.value,
    required this.data,
    required this.onRetry,
    this.errorTitle = 'Chargement impossible',
    this.loadingMessage,
  });

  final AsyncValue<T> value;
  final Widget Function(T data) data;
  final VoidCallback onRetry;
  final String errorTitle;
  final String? loadingMessage;

  static String messageOf(Object error) =>
      error is Failure ? error.message : 'Une erreur inattendue est survenue.';

  @override
  Widget build(BuildContext context) {
    if (value.hasValue) return data(value.requireValue);
    if (value.hasError) {
      return FeedbackState.error(
        title: errorTitle,
        message: messageOf(value.error!),
        onAction: onRetry,
      );
    }
    return AppLoader(message: loadingMessage);
  }
}
