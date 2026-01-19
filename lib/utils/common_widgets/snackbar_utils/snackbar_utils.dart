import 'package:flutter/material.dart';

String? _lastSnackMessage;
DateTime? _lastSnackTime;

void showInstantSnackBar(
  BuildContext context,
  String message, {
  Color? backgroundColor,
  Duration duration = const Duration(seconds: 4), // Increased default slightly to allow time to click X
  Duration debounceDuration = const Duration(milliseconds: 500),
}) {
  final messenger = ScaffoldMessenger.of(context);
  final theme = Theme.of(context);

  // Debounce identical messages
  final now = DateTime.now();
  if (_lastSnackMessage == message &&
      _lastSnackTime != null &&
      now.difference(_lastSnackTime!) < debounceDuration) {
    return; 
  }

  _lastSnackMessage = message;
  _lastSnackTime = now;

  // Clear everything before showing
  messenger.clearSnackBars();
  messenger.hideCurrentSnackBar();

  // Show the new snackbar
  messenger.showSnackBar(
    SnackBar(
      content: Row(
        children: [
          Expanded(child: Text(message)),
          const SizedBox(width: 8),
          InkWell(
            onTap: () {
              messenger.hideCurrentSnackBar();
            },
            child: Icon(
              Icons.close,
              color: theme.snackBarTheme.contentTextStyle?.color ?? Colors.white,
              size: 20,
            ),
          ),
        ],
      ),
      backgroundColor:
          backgroundColor ?? theme.snackBarTheme.backgroundColor,
      duration: duration,
      behavior: SnackBarBehavior.floating,
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0), // Adjust padding for row
    ),
  );
}