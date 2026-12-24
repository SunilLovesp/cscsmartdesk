import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../features/backup/data/backup_archive.dart';
import 'storage_startup.dart';

/// Shown instead of the app when the encrypted database cannot be opened.
/// Offers: try again, restore a backup (needs its password), or start with
/// an empty database (the unreadable file is kept aside, not deleted).
class StartupProblemApp extends StatelessWidget {
  const StartupProblemApp({
    super.key,
    required this.startup,
    required this.onRetry,
    required this.onRestore,
    required this.onStartFresh,
  });

  final StorageStartup startup;
  final VoidCallback onRetry;

  /// Restores [file] with [password]; returns an error message or null.
  final Future<String?> Function(File file, String password) onRestore;
  final Future<void> Function() onStartFresh;

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light(),
    darkTheme: AppTheme.dark(),
    home: _ProblemPage(app: this),
  );
}

class _ProblemPage extends StatefulWidget {
  const _ProblemPage({required this.app});
  final StartupProblemApp app;

  @override
  State<_ProblemPage> createState() => _ProblemPageState();
}

class _ProblemPageState extends State<_ProblemPage> {
  var _busy = false;
  String? _error;

  String get _explanation => switch (widget.app.startup.problem) {
    StartupProblem.keychainUnavailable =>
      'SmartDesk could not read its key from the system credential store (Keychain / Windows Credential Manager). '
          'Make sure you are signed in to your usual user account, then try again.',
    StartupProblem.keyMissing =>
      'The database on this computer is encrypted, but its key is no longer in the system credential store '
          '(for example after the user account or Keychain was reset). Without the key the data cannot be read.',
    StartupProblem.keyMismatch => 'The key in the system credential store does not open the database on this computer.',
    StartupProblem.encryptionFailed =>
      'SmartDesk could not encrypt its database. Nothing was changed: the data is as it was before.',
    null => '',
  };

  Future<void> _restore() async {
    final picked = await FilePicker.pickFiles(
      dialogTitle: 'Choose a SmartDesk backup',
      type: FileType.custom,
      allowedExtensions: const [backupExtension],
    );
    final path = picked.isEmpty ? null : picked.first.path;
    if (path == null || !mounted) return;
    final password = await showDialog<String>(
      context: context,
      builder: (context) {
        final c = TextEditingController();
        return AlertDialog(
          title: const Text('Backup password'),
          content: TextField(
            controller: c,
            autofocus: true,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'Password'),
            onSubmitted: (v) => Navigator.pop(context, v),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            FilledButton(onPressed: () => Navigator.pop(context, c.text), child: const Text('Restore')),
          ],
        );
      },
    );
    if (password == null) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final error = await widget.app.onRestore(File(path), password);
    if (mounted) {
      setState(() {
        _busy = false;
        _error = error;
      });
    }
  }

  Future<void> _fresh() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Start with an empty database?'),
        content: const Text(
          'SmartDesk starts empty. The unreadable database is kept in the data folder (renamed, not deleted), so it '
          'can still be opened if the key turns up. Customer files that need the old key stay unreadable.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Start empty')),
        ],
      ),
    );
    if (ok != true) return;
    setState(() => _busy = true);
    await widget.app.onStartFresh();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = widget.app.startup.problem;
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.lock_reset, size: 48, color: theme.colorScheme.error),
                const SizedBox(height: 16),
                Text('SmartDesk cannot open its data', style: theme.textTheme.headlineSmall),
                const SizedBox(height: 12),
                Text(_explanation),
                if (widget.app.startup.detail.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(widget.app.startup.detail, style: theme.textTheme.bodySmall),
                ],
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
                ],
                const SizedBox(height: 24),
                if (_busy)
                  const LinearProgressIndicator()
                else
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      FilledButton.icon(
                        onPressed: widget.app.onRetry,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Try again'),
                      ),
                      if (p != StartupProblem.keychainUnavailable && p != StartupProblem.encryptionFailed) ...[
                        OutlinedButton.icon(
                          onPressed: _restore,
                          icon: const Icon(Icons.restore),
                          label: const Text('Restore a backup…'),
                        ),
                        TextButton(onPressed: _fresh, child: const Text('Start with an empty database…')),
                      ],
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
