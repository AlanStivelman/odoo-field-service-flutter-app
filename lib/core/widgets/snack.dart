import 'package:flutter/material.dart';

/// Short messages at the bottom of the screen.
void showSnack(BuildContext context, String message, {bool error = false, SnackBarAction? action}) {
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(message),
      action: action,
      backgroundColor: error ? Theme.of(context).colorScheme.error : null,
    ));
}
