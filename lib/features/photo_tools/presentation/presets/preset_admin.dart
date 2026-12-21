import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../security/app_lock_controller.dart';
import '../../../../widgets/app_messenger.dart';

/// Whether preset editing is unlocked for this session.
///
/// When an app PIN is set, only someone who knows it (the administrator)
/// can change presets. Without a PIN, editing is open, and the Presets tab
/// suggests setting one.
class PresetAdminController extends Notifier<bool> {
  @override
  bool build() {
    // Re-lock when the app is locked.
    ref.listen(appLockProvider.select((s) => s.locked), (_, locked) {
      if (locked) state = false;
    });
    return false;
  }

  bool get canEdit => state || !ref.read(appLockProvider).pinConfigured;

  /// Asks for the PIN if needed. Returns true if editing is allowed.
  Future<bool> ensure(BuildContext context) async {
    if (canEdit) return true;
    final controller = TextEditingController();
    final pin = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Administrator PIN'),
        content: SizedBox(
          width: 320,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Enter the app PIN to edit portal presets.'),
              const SizedBox(height: 12),
              TextField(
                controller: controller,
                autofocus: true,
                obscureText: true,
                maxLength: AppConstants.pinMaxLength,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(labelText: 'PIN', counterText: ''),
                onSubmitted: (v) => Navigator.pop(context, v),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, controller.text), child: const Text('Unlock')),
        ],
      ),
    );
    if (pin == null) return false;
    if (await ref.read(appLockProvider.notifier).verifyPin(pin)) {
      state = true;
      return true;
    }
    showAppMessage('Incorrect PIN', error: true);
    return false;
  }

  void lock() => state = false;
}

final presetAdminProvider = NotifierProvider<PresetAdminController, bool>(PresetAdminController.new);
