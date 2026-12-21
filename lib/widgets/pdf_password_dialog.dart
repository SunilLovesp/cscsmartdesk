import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_tokens.dart';

/// Asks for a PDF's password. Returns null if cancelled.
Future<String?> askPdfPassword(BuildContext context, String fileName, {required bool wrong}) {
  final controller = TextEditingController();
  var obscure = true;
  return showDialog<String>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        title: const Text('Password-protected PDF'),
        content: SizedBox(
          width: 380,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('"$fileName" needs a password to open.'),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'e-Aadhaar: the first 4 letters of the name in CAPITALS followed by the year of birth (e.g. SURE1990).',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: controller,
                autofocus: true,
                obscureText: obscure,
                decoration: InputDecoration(
                  labelText: 'Password',
                  errorText: wrong ? 'That password is not correct. Try again.' : null,
                  suffixIcon: IconButton(
                    tooltip: obscure ? 'Show password' : 'Hide password',
                    onPressed: () => setState(() => obscure = !obscure),
                    icon: Icon(obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                  ),
                ),
                onSubmitted: (v) => Navigator.pop(context, v),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'The password is used only to open the file on this computer. It is not saved.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: context.appColors.muted),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, controller.text), child: const Text('Open')),
        ],
      ),
    ),
  );
}
