import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../security/app_lock_controller.dart';
import '../../../security/biometric_service.dart';
import '../../../widgets/ui_bits.dart';
import '../../settings/presentation/settings_controller.dart';

class LockScreen extends ConsumerStatefulWidget {
  const LockScreen({super.key});

  @override
  ConsumerState<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends ConsumerState<LockScreen> {
  final _pin = TextEditingController();
  final _focus = FocusNode();
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _pin.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || _pin.text.isEmpty) return;
    setState(() => _busy = true);
    final error = await ref.read(appLockProvider.notifier).unlockWithPin(_pin.text);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = error;
    });
    if (error != null) {
      _pin.clear();
      _focus.requestFocus();
    }
  }

  Future<void> _deviceAuth() async {
    final ok = await ref.read(appLockProvider.notifier).unlockWithDeviceAuth();
    if (!ok && mounted) setState(() => _error = 'Device authentication was not completed');
  }

  @override
  Widget build(BuildContext context) {
    final platform = ref.watch(appPlatformProvider);
    final allowDeviceAuth = ref.watch(settingsControllerProvider.select((s) => s.allowDeviceAuth));
    final deviceAuthAvailable = ref.watch(biometricAvailableProvider).value ?? false;
    final theme = Theme.of(context);

    final scheme = theme.colorScheme;
    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: theme.brightness == Brightness.dark
                ? [AppPalette.dark950, const Color(0xFF10264D)]
                : [AppPalette.blue50, AppPalette.blue200],
          ),
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.xxl),
              decoration: BoxDecoration(
                color: scheme.surface,
                borderRadius: AppRadius.xlAll,
                border: Border.all(color: scheme.outlineVariant),
                boxShadow: [
                  BoxShadow(color: Colors.black.withValues(alpha: 0.12), blurRadius: 40, offset: const Offset(0, 16)),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const IconBadge(Icons.lock_outline_rounded, size: 64),
                  const SizedBox(height: AppSpacing.lg),
                  Text(AppConstants.appName, style: theme.textTheme.headlineSmall),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Enter your PIN to continue',
                    style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  TextField(
                    controller: _pin,
                    focusNode: _focus,
                    autofocus: true,
                    obscureText: true,
                    obscuringCharacter: '●',
                    enabled: !_busy,
                    keyboardType: TextInputType.number,
                    maxLength: AppConstants.pinMaxLength,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall?.copyWith(letterSpacing: 10),
                    decoration: InputDecoration(hintText: 'PIN', errorText: _error, counterText: ''),
                    onSubmitted: (_) => _submit(),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _busy ? null : _submit,
                      child: _busy
                          ? const SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : const Text('Unlock'),
                    ),
                  ),
                  if (allowDeviceAuth && deviceAuthAvailable) ...[
                    const SizedBox(height: AppSpacing.sm),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: _deviceAuth,
                        icon: Icon(platform.isMacOS ? Icons.fingerprint : Icons.face_outlined),
                        label: Text(platform.isMacOS ? 'Use Touch ID' : 'Use Windows Hello'),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
