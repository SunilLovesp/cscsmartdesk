import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../security/app_lock_controller.dart';
import '../../../widgets/app_card.dart';
import 'customer_privacy.dart';

/// Shows [child] only while customer data is unlocked; records activity so
/// the lock timer restarts while the operator works.
class PrivacyGate extends ConsumerWidget {
  const PrivacyGate({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unlocked = ref.watch(customerPrivacyProvider);
    if (unlocked) {
      final c = ref.read(customerPrivacyProvider.notifier);
      return Listener(
        onPointerDown: (_) => c.touch(),
        onPointerSignal: (_) => c.touch(),
        child: Focus(
          onKeyEvent: (_, _) {
            c.touch();
            return KeyEventResult.ignored;
          },
          child: child,
        ),
      );
    }
    final theme = Theme.of(context);
    final pinSet = ref.watch(appLockProvider.select((s) => s.pinConfigured));
    // Scrolls rather than overflowing when little height is left.
    return Center(
      child: SingleChildScrollView(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: AppCard(
            padding: const EdgeInsets.all(AppSpacing.xxl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.lock_person_outlined, size: 48, color: theme.colorScheme.primary),
                const SizedBox(height: AppSpacing.md),
                Text('Customer data is locked', style: theme.textTheme.titleLarge),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Details are encrypted and hidden until unlocked. They lock again after a few minutes without activity.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
                const SizedBox(height: AppSpacing.xl),
                FilledButton.icon(
                  onPressed: () => ref.read(customerPrivacyProvider.notifier).unlock(context),
                  icon: const Icon(Icons.lock_open, size: 18),
                  label: Text(pinSet ? 'Unlock with PIN' : 'Open customer data'),
                ),
                if (!pinSet) ...[
                  const SizedBox(height: AppSpacing.lg),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(color: context.appColors.warningContainer, borderRadius: AppRadius.mdAll),
                    child: Row(
                      children: [
                        Icon(Icons.warning_amber_rounded, color: context.appColors.warning),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            'No app PIN is set, so anyone at this computer can open customer data.',
                            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface),
                          ),
                        ),
                        TextButton(onPressed: () => context.go(AppRoutes.security), child: const Text('Set PIN')),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
