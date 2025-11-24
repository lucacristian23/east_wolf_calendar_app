import 'package:flutter/material.dart';

String? _lastSnackMessage;
DateTime? _lastSnackTime;

void showInstantSnackBar(
  BuildContext context,
  String message, {
  Color? backgroundColor,
  Duration duration = const Duration(seconds: 2),
  Duration debounceDuration = const Duration(milliseconds: 500),
}) {
  final messenger = ScaffoldMessenger.of(context);

  // Debounce identical messages
  final now = DateTime.now();
  if (_lastSnackMessage == message &&
      _lastSnackTime != null &&
      now.difference(_lastSnackTime!) < debounceDuration) {
    return; // Prevent showing the same message too quickly
  }

  _lastSnackMessage = message;
  _lastSnackTime = now;

  // Clear everything before showing
  messenger.clearSnackBars();
  messenger.hideCurrentSnackBar();

  // Show the new snackbar
  messenger.showSnackBar(
    SnackBar(
      content: Text(message),
      backgroundColor:
          backgroundColor ?? Theme.of(context).snackBarTheme.backgroundColor,
      duration: duration,
      behavior: SnackBarBehavior.floating,
    ),
  );
}
