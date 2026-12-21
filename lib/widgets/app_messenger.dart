import 'package:flutter/material.dart';

/// Lets services and shortcut handlers show snackbars without a
/// BuildContext below the Scaffold.
final scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

void showAppMessage(String message, {bool error = false}) {
  final messenger = scaffoldMessengerKey.currentState;
  if (messenger == null) return;
  final scheme = Theme.of(messenger.context).colorScheme;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        width: 480,
        backgroundColor: error ? scheme.error : null,
      ),
    );
}
