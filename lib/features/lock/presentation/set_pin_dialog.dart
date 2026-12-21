import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/app_constants.dart';
import '../../../security/app_lock_controller.dart';

/// Asks for a new PIN twice. Returns the PIN, or null if cancelled.
Future<String?> showSetPinDialog(BuildContext context) =>
    showDialog<String>(context: context, builder: (_) => const _SetPinDialog());

class _SetPinDialog extends StatefulWidget {
  const _SetPinDialog();

  @override
  State<_SetPinDialog> createState() => _SetPinDialogState();
}

class _SetPinDialogState extends State<_SetPinDialog> {
  final _pin = TextEditingController();
  final _confirm = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _pin.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _save() {
    if (!AppLockController.isValidPin(_pin.text)) {
      setState(() => _error = 'Use ${AppConstants.pinMinLength}–${AppConstants.pinMaxLength} digits');
    } else if (_pin.text != _confirm.text) {
      setState(() => _error = 'PINs do not match');
    } else {
      Navigator.pop(context, _pin.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    InputDecoration deco(String label, [String? error]) =>
        InputDecoration(labelText: label, errorText: error, counterText: '');
    final formatters = [FilteringTextInputFormatter.digitsOnly];
    return AlertDialog(
      title: const Text('Set unlock PIN'),
      content: SizedBox(
        width: 320,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _pin,
              autofocus: true,
              obscureText: true,
              maxLength: AppConstants.pinMaxLength,
              inputFormatters: formatters,
              decoration: deco('New PIN'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _confirm,
              obscureText: true,
              maxLength: AppConstants.pinMaxLength,
              inputFormatters: formatters,
              decoration: deco('Confirm PIN', _error),
              onSubmitted: (_) => _save(),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}
