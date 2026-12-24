import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../../../app/storage_startup.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/navigation/app_sections.dart';
import '../../../core/providers/core_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../security/secure_storage_service.dart';
import '../../../utils/file_utils.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/app_messenger.dart';
import '../../../widgets/page_scaffold.dart';
import '../../../widgets/ui_bits.dart';
import '../../crm/domain/crm_models.dart';
import '../../customers/data/customer_repository.dart';
import '../../customers/presentation/customer_privacy.dart';
import '../../documents/presentation/widgets/file_drop_zone.dart';
import '../../settings/presentation/settings_controller.dart';
import '../data/backup_archive.dart';
import '../data/backup_service.dart';

/// Bumped to re-read the backups folder after changes.
class _LocalRefresh extends Notifier<int> {
  @override
  int build() => 0;
  void bump() => state++;
}

final _localRefreshProvider = NotifierProvider<_LocalRefresh, int>(_LocalRefresh.new);

final _localBackupsProvider = Provider<List<File>>((ref) {
  ref.watch(_localRefreshProvider);
  ref.watch(backupHistoryProvider);
  return ref.watch(backupServiceProvider).localBackups();
});

final _rememberedPasswordProvider = FutureProvider<bool>((ref) async {
  ref.watch(_localRefreshProvider);
  return await ref.watch(secureStorageProvider).read(SecureKeys.backupPassword) != null;
});

/// Backup & Restore.
class BackupScreen extends ConsumerWidget {
  const BackupScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pending = ref.watch(backupServiceProvider).restorePending;
    return PageScaffold(
      title: AppSections.backup.label,
      subtitle: AppSections.backup.description,
      padBody: false,
      actions: [
        OutlinedButton.icon(
          onPressed: () => startRestore(context, ref),
          icon: const Icon(Icons.settings_backup_restore, size: 18),
          label: const Text('Restore…'),
        ),
        FilledButton.icon(
          onPressed: () => startBackup(context, ref, BackupDestination.thisComputer),
          icon: const Icon(Icons.backup_outlined, size: 18),
          label: const Text('Back up now'),
        ),
      ],
      body: FileDropZone(
        dropId: 'backup-restore',
        label: 'Drop a SmartDesk backup (.sdbackup) to restore it',
        onFiles: (paths) {
          final f = paths.where((x) => x.toLowerCase().endsWith('.$backupExtension')).firstOrNull;
          if (f == null) return showAppMessage('That is not a SmartDesk backup (.$backupExtension)', error: true);
          startRestore(context, ref, file: File(f));
        },
        child: ListView(
          padding: pageScrollPadding,
          children: [
            if (pending) ...[const _PendingRestore(), const SizedBox(height: AppSpacing.lg)],
            const _Destinations(),
            const SizedBox(height: AppSpacing.lg),
            const _Automatic(),
            const SizedBox(height: AppSpacing.lg),
            const _LocalBackups(),
            const SizedBox(height: AppSpacing.lg),
            const _History(),
            const SizedBox(height: AppSpacing.lg),
            const _WhatIsInside(),
          ],
        ),
      ),
    );
  }
}

// ------------------------------------------------------------- backing up

/// Asks for a new backup password (twice).
Future<String?> askNewBackupPassword(BuildContext context, {String title = 'Backup password'}) => showDialog<String>(
  context: context,
  builder: (_) => _NewPasswordDialog(title: title),
);

class _NewPasswordDialog extends StatefulWidget {
  const _NewPasswordDialog({required this.title});
  final String title;

  @override
  State<_NewPasswordDialog> createState() => _NewPasswordDialogState();
}

class _NewPasswordDialogState extends State<_NewPasswordDialog> {
  final _a = TextEditingController();
  final _b = TextEditingController();
  var _show = false;
  String? _error;

  @override
  void dispose() {
    _a.dispose();
    _b.dispose();
    super.dispose();
  }

  void _ok() {
    final problem = backupPasswordProblem(_a.text);
    if (problem != null) return setState(() => _error = problem);
    if (_a.text != _b.text) return setState(() => _error = 'The two passwords are different.');
    Navigator.pop(context, _a.text);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.title),
    content: SizedBox(
      width: 420,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'The backup holds all customer data, encrypted with this password. Without it the backup cannot be '
            'opened, and SmartDesk cannot recover a forgotten password. Write it down and keep it safe.',
          ),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: _a,
            autofocus: true,
            obscureText: !_show,
            decoration: InputDecoration(
              labelText: 'Password (at least 8 characters)',
              suffixIcon: IconButton(
                tooltip: _show ? 'Hide' : 'Show',
                icon: Icon(_show ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 18),
                onPressed: () => setState(() => _show = !_show),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextField(
            controller: _b,
            obscureText: !_show,
            decoration: const InputDecoration(labelText: 'Type it again'),
            onSubmitted: (_) => _ok(),
          ),
          if (_error != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ],
        ],
      ),
    ),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
      FilledButton(onPressed: _ok, child: const Text('Continue')),
    ],
  );
}

Future<String?> _askPassword(BuildContext context, {String title = 'Backup password', String? message}) =>
    showDialog<String>(
      context: context,
      builder: (context) {
        final c = TextEditingController();
        return AlertDialog(
          title: Text(title),
          content: SizedBox(
            width: 400,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (message != null) ...[Text(message), const SizedBox(height: AppSpacing.md)],
                TextField(
                  controller: c,
                  autofocus: true,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'Password'),
                  onSubmitted: (v) => Navigator.pop(context, v),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            FilledButton(onPressed: () => Navigator.pop(context, c.text), child: const Text('Continue')),
          ],
        );
      },
    );

/// Explicit consent before customer data leaves the computer.
Future<bool> askCloudConsent(BuildContext context) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) {
        var agreed = false;
        return StatefulBuilder(
          builder: (context, setState) => AlertDialog(
            title: const Text('Back up to a cloud folder?'),
            content: SizedBox(
              width: 460,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'SmartDesk has no cloud service of its own. It saves the backup into a folder that your cloud '
                    'app (OneDrive, Google Drive, iCloud Drive, Dropbox…) uploads. The backup contains all customer '
                    'data — names, addresses, documents, bills — encrypted with your backup password. The cloud '
                    'provider stores the encrypted file; anyone with the file and the password can read it.',
                  ),
                  const SizedBox(height: AppSpacing.md),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: agreed,
                    onChanged: (v) => setState(() => agreed = v ?? false),
                    title: const Text('I agree to upload an encrypted copy of customer data to my cloud storage.'),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
              FilledButton(
                onPressed: agreed ? () => Navigator.pop(context, true) : null,
                child: const Text('Continue'),
              ),
            ],
          ),
        );
      },
    ) ==
    true;

/// Runs a backup with a progress dialog.
Future<void> startBackup(BuildContext context, WidgetRef ref, BackupDestination destination) async {
  final privacy = ref.read(customerPrivacyProvider.notifier);
  final service = ref.read(backupServiceProvider);
  final dirs = ref.read(appDirectoriesProvider);
  if (destination == BackupDestination.cloud && !await askCloudConsent(context)) return;
  if (!context.mounted) return;
  final name = backupFileName(DateTime.now());
  File out;
  if (destination == BackupDestination.thisComputer) {
    out = File(p.join(dirs.backups.path, name));
  } else {
    final folder = await FilePicker.pickDirectory(
      dialogTitle: destination == BackupDestination.cloud
          ? 'Choose a folder your cloud app syncs (OneDrive, Google Drive, iCloud Drive…)'
          : 'Choose where to save the backup (e.g. a USB drive)',
    );
    if (folder == null || !context.mounted) return;
    out = File(p.join(folder.toFilePath(), name));
    if (destination == BackupDestination.folder && looksCloudSynced(out.path)) {
      // Picked a synced folder as a plain folder: it still leaves the computer.
      if (!await askCloudConsent(context)) return;
      destination = BackupDestination.cloud;
    }
  }
  if (!context.mounted) return;
  if (privacy.pinConfigured &&
      !await privacy.confirmSensitive(
        context,
        title: 'Back up all data',
        message: 'A backup contains every customer, bill and document.',
        action: 'Back up',
        destructive: false,
      )) {
    return;
  }
  if (!context.mounted) return;
  final password = await askNewBackupPassword(context);
  if (password == null || !context.mounted) return;
  final progress = ValueNotifier<double?>(null);
  final dialog = showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _ProgressDialog(title: 'Backing up…', progress: progress),
  );
  try {
    final r = await service.create(
      out,
      password: password,
      destination: destination,
      onProgress: (d, t) => progress.value = t == 0 ? null : d / t,
    );
    await ref
        .read(sealedStoreProvider)
        .audit(AccessAction.backupMade, '${destination.label}, ${FileUtils.formatBytes(r.sizeBytes)}');
    ref.read(_localRefreshProvider.notifier).bump();
    showAppMessage('Backup saved: ${p.basename(r.file.path)} (${FileUtils.formatBytes(r.sizeBytes)})');
  } on AppException catch (e) {
    showAppMessage(e.message, error: true);
  } on FileSystemException catch (e) {
    showAppMessage('Could not save the backup: ${e.osError?.message ?? e.message}', error: true);
  } finally {
    if (context.mounted) Navigator.of(context, rootNavigator: true).pop();
    await dialog;
    progress.dispose();
  }
}

class _ProgressDialog extends StatelessWidget {
  const _ProgressDialog({required this.title, required this.progress});
  final String title;
  final ValueNotifier<double?> progress;

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(title),
    content: SizedBox(
      width: 360,
      child: ValueListenableBuilder<double?>(
        valueListenable: progress,
        builder: (context, v, _) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LinearProgressIndicator(value: v),
            const SizedBox(height: AppSpacing.sm),
            Text(v == null ? 'Preparing…' : '${(v * 100).round()}%'),
          ],
        ),
      ),
    ),
  );
}

// -------------------------------------------------------------- restoring

/// Picks (or takes) a backup, shows what is in it, and stages it.
Future<void> startRestore(BuildContext context, WidgetRef ref, {File? file}) async {
  final service = ref.read(backupServiceProvider);
  final privacy = ref.read(customerPrivacyProvider.notifier);
  var source = file;
  if (source == null) {
    final picked = await FilePicker.pickFiles(
      dialogTitle: 'Choose a SmartDesk backup',
      type: FileType.custom,
      allowedExtensions: const [backupExtension],
    );
    final path = picked.isEmpty ? null : picked.first.path;
    if (path == null) return;
    source = File(path);
  }
  if (!context.mounted) return;
  final password = await _askPassword(context, message: p.basename(source.path));
  if (password == null || !context.mounted) return;

  BackupManifest m;
  try {
    m = (await OpenedBackup.open(source, password)).manifest;
  } on AppException catch (e) {
    showAppMessage(e.message, error: true);
    return;
  } on FileSystemException catch (e) {
    showAppMessage('Could not read the backup: ${e.osError?.message ?? e.message}', error: true);
    return;
  }
  if (!context.mounted) return;
  final current = await service.counts();
  if (!context.mounted) return;
  final loc = MaterialLocalizations.of(context);
  final go = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Restore this backup?'),
      content: SizedBox(
        width: 460,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Made ${loc.formatFullDate(m.createdAt)} at ${loc.formatTimeOfDay(TimeOfDay.fromDateTime(m.createdAt))}'
              '${m.automatic ? ' (automatic)' : ''} by SmartDesk ${m.appVersion}.',
            ),
            const SizedBox(height: AppSpacing.md),
            Table(
              columnWidths: const {0: FlexColumnWidth(2), 1: FlexColumnWidth(), 2: FlexColumnWidth()},
              children: [
                const TableRow(
                  children: [
                    Text(''),
                    Text('In the backup', style: TextStyle(fontWeight: FontWeight.w600)),
                    Text('Now', style: TextStyle(fontWeight: FontWeight.w600)),
                  ],
                ),
                for (final (k, label) in const [
                  ('customers', 'Customers'),
                  ('applications', 'Applications'),
                  ('bills', 'Bills'),
                  ('documents', 'Documents'),
                  ('walletEntries', 'Wallet entries'),
                ])
                  TableRow(children: [Text(label), Text('${m.counts[k] ?? 0}'), Text('${current[k] ?? 0}')]),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            const Text(
              'Restoring replaces everything now in SmartDesk with the backup, including settings and the PIN '
              'saved in it. The current data is kept aside in the "before_restore" folder until the next restore. '
              'SmartDesk finishes the restore when it next starts.',
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
        FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Restore')),
      ],
    ),
  );
  if (go != true || !context.mounted) return;
  if (privacy.pinConfigured &&
      !await privacy.confirmSensitive(
        context,
        title: 'Restore a backup',
        message: 'Everything now in SmartDesk is replaced.',
        action: 'Restore',
      )) {
    return;
  }
  if (!context.mounted) return;
  final progress = ValueNotifier<double?>(null);
  final dialog = showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _ProgressDialog(title: 'Checking and unpacking the backup…', progress: progress),
  );
  var staged = false;
  try {
    await service.stageRestore(source, password, onProgress: (d, t) => progress.value = t == 0 ? null : d / t);
    await ref.read(sealedStoreProvider).audit(AccessAction.restoreStaged, BackupService.summarise(m.counts));
    staged = true;
  } on AppException catch (e) {
    showAppMessage(e.message, error: true);
  } on FileSystemException catch (e) {
    showAppMessage('Could not unpack the backup: ${e.osError?.message ?? e.message}', error: true);
  } finally {
    if (context.mounted) Navigator.of(context, rootNavigator: true).pop();
    await dialog;
    progress.dispose();
  }
  ref.read(_localRefreshProvider.notifier).bump();
  if (staged && context.mounted) await _askToQuit(context);
}

Future<void> _askToQuit(BuildContext context) async {
  final quit = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Restore ready'),
      content: const Text(
        'The backup checked out and is ready. Close SmartDesk and open it again to finish restoring. '
        'Until then, changes you make are replaced by the backup.',
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Later')),
        FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Close SmartDesk now')),
      ],
    ),
  );
  if (quit == true) exit(0);
}

class _PendingRestore extends ConsumerWidget {
  const _PendingRestore();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.appColors;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(color: c.warningContainer, borderRadius: AppRadius.lgAll),
      child: Row(
        children: [
          const Icon(Icons.restore),
          const SizedBox(width: AppSpacing.md),
          const Expanded(child: Text('A restore is ready. Close SmartDesk and open it again to finish it.')),
          TextButton(
            onPressed: () async {
              await ref.read(backupServiceProvider).cancelStagedRestore();
              ref.read(_localRefreshProvider.notifier).bump();
              ref.invalidate(backupServiceProvider);
              showAppMessage('Restore cancelled');
            },
            child: const Text('Cancel restore'),
          ),
          FilledButton(onPressed: () => exit(0), child: const Text('Close now')),
        ],
      ),
    );
  }
}

// ----------------------------------------------------------------- cards

class _Destinations extends ConsumerWidget {
  const _Destinations();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    Widget tile(BackupDestination d, IconData icon, String body, String action) => SizedBox(
      width: 330,
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconBadge(icon, size: 36),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(child: Text(d.label, style: theme.textTheme.titleSmall)),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              SizedBox(height: 60, child: Text(body, style: theme.textTheme.bodySmall)),
              const SizedBox(height: AppSpacing.sm),
              OutlinedButton(onPressed: () => startBackup(context, ref, d), child: Text(action)),
            ],
          ),
        ),
      ),
    );
    return SectionCard(
      title: 'Back up',
      subtitle: 'One encrypted file with everything: database, customer documents, settings and keys',
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          children: [
            tile(
              BackupDestination.thisComputer,
              Icons.computer_outlined,
              'In SmartDesk\'s data folder. Quick to restore after a mistake, but lost with the computer — keep '
                  'another copy elsewhere.',
              'Back up here',
            ),
            tile(
              BackupDestination.folder,
              Icons.usb_outlined,
              'A USB drive, external disk or network folder. Survives a broken computer. Keep the drive somewhere '
                  'safe.',
              'Choose folder or drive…',
            ),
            tile(
              BackupDestination.cloud,
              Icons.cloud_upload_outlined,
              'A folder your cloud app syncs. Only with your consent: the encrypted backup is uploaded by that app.',
              'Choose cloud folder…',
            ),
          ],
        ),
      ),
    );
  }
}

class _Automatic extends ConsumerWidget {
  const _Automatic();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsControllerProvider);
    final remembered = ref.watch(_rememberedPasswordProvider).value ?? false;
    final last = ref
        .watch(backupHistoryProvider)
        .value
        ?.where((h) => h.automatic && h.ok && h.action == 'backup')
        .firstOrNull;
    final loc = MaterialLocalizations.of(context);
    final on = settings.autoBackupDaily && remembered;
    return SectionCard(
      title: 'Automatic backups',
      subtitle: 'Once a day to this computer; the newest ${BackupService.automaticToKeep} are kept',
      child: Column(
        children: [
          SwitchListTile(
            secondary: const Icon(Icons.schedule),
            title: const Text('Back up every day'),
            subtitle: Text(
              on
                  ? (last == null
                        ? 'The first one runs a few minutes after SmartDesk starts.'
                        : 'Last: ${loc.formatMediumDate(last.at)} ${loc.formatTimeOfDay(TimeOfDay.fromDateTime(last.at))}')
                  : 'Needs a backup password, remembered in the system credential store.',
            ),
            value: on,
            onChanged: (v) async {
              final secure = ref.read(secureStorageProvider);
              final settingsCtl = ref.read(settingsControllerProvider.notifier);
              if (v) {
                final pw = await askNewBackupPassword(context, title: 'Password for automatic backups');
                if (pw == null) return;
                await secure.write(SecureKeys.backupPassword, pw);
              } else {
                await secure.delete(SecureKeys.backupPassword);
              }
              await settingsCtl.updateSettings((s) => s.copyWith(autoBackupDaily: v));
              ref.read(_localRefreshProvider.notifier).bump();
            },
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.md),
            child: Text(
              'Automatic backups stay on this computer. Copy one to a USB drive now and then (Backups on this '
              'computer → Save a copy), so a broken or stolen computer does not take every copy with it.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}

class _LocalBackups extends ConsumerWidget {
  const _LocalBackups();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final files = ref.watch(_localBackupsProvider);
    final theme = Theme.of(context);
    return SectionCard(
      title: 'Backups on this computer',
      subtitle: files.isEmpty ? 'None yet' : '${files.length} file${files.length == 1 ? '' : 's'}',
      child: files.isEmpty
          ? const Padding(padding: EdgeInsets.all(AppSpacing.xl), child: Text('Use "Back up now" to make one.'))
          : Column(
              children: [
                for (final f in files)
                  ListTile(
                    leading: Icon(
                      p.basename(f.path).contains('-auto-') ? Icons.schedule : Icons.backup_outlined,
                      size: 20,
                    ),
                    title: Text(p.basename(f.path)),
                    subtitle: Text(FileUtils.formatBytes(f.lengthSync())),
                    trailing: Wrap(
                      spacing: AppSpacing.xs,
                      children: [
                        TextButton(
                          onPressed: () => startRestore(context, ref, file: f),
                          child: const Text('Restore'),
                        ),
                        TextButton(
                          onPressed: () async {
                            final folder = await FilePicker.pickDirectory(
                              dialogTitle: 'Choose where to save a copy (e.g. a USB drive)',
                            );
                            if (folder == null) return;
                            final path = p.join(folder.toFilePath(), p.basename(f.path));
                            if (looksCloudSynced(path) && context.mounted && !await askCloudConsent(context)) return;
                            try {
                              await f.copy(path);
                              showAppMessage('Copy saved');
                            } on FileSystemException catch (e) {
                              showAppMessage('Could not save: ${e.osError?.message ?? e.message}', error: true);
                            }
                          },
                          child: const Text('Save a copy…'),
                        ),
                        IconButton(
                          tooltip: 'Delete',
                          icon: Icon(Icons.delete_outline, size: 18, color: theme.colorScheme.error),
                          onPressed: () async {
                            final ok = await showDialog<bool>(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: const Text('Delete this backup?'),
                                content: Text(p.basename(f.path)),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context, false),
                                    child: const Text('Cancel'),
                                  ),
                                  FilledButton(
                                    onPressed: () => Navigator.pop(context, true),
                                    child: const Text('Delete'),
                                  ),
                                ],
                              ),
                            );
                            if (ok != true) return;
                            await f.delete();
                            ref.read(_localRefreshProvider.notifier).bump();
                          },
                        ),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }
}

class _History extends ConsumerWidget {
  const _History();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rows = ref.watch(backupHistoryProvider).value ?? const [];
    final loc = MaterialLocalizations.of(context);
    final theme = Theme.of(context);
    return SectionCard(
      title: 'Backup history',
      subtitle: 'Backups and restores, newest first',
      child: rows.isEmpty
          ? const Padding(padding: EdgeInsets.all(AppSpacing.xl), child: Text('Nothing yet.'))
          : Column(
              children: [
                for (final h in rows.take(30))
                  ListTile(
                    dense: true,
                    leading: Icon(
                      h.ok ? (h.action == 'backup' ? Icons.backup_outlined : Icons.restore) : Icons.error_outline,
                      size: 18,
                      color: h.ok ? null : theme.colorScheme.error,
                    ),
                    title: Text(
                      [
                        switch (h.action) {
                          'backup' => h.automatic ? 'Automatic backup' : 'Backup',
                          'restore' => 'Restore started',
                          _ => 'Restore finished',
                        },
                        if (h.action == 'backup') BackupDestination.parse(h.destination).label,
                        if (h.sizeBytes > 0) FileUtils.formatBytes(h.sizeBytes),
                      ].join(' · '),
                    ),
                    subtitle: Text([h.message, if (h.path.isNotEmpty) h.path].join('\n')),
                    isThreeLine: h.path.isNotEmpty,
                    trailing: Text(
                      '${loc.formatMediumDate(h.at)} ${loc.formatTimeOfDay(TimeOfDay.fromDateTime(h.at))}',
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
              ],
            ),
    );
  }
}

class _WhatIsInside extends StatelessWidget {
  const _WhatIsInside();

  @override
  Widget build(BuildContext context) {
    Widget point(IconData icon, String title, String body) =>
        ListTile(leading: Icon(icon), title: Text(title), subtitle: Text(body));
    return SectionCard(
      title: 'About backups',
      child: Column(
        children: [
          point(
            Icons.inventory_2_outlined,
            'What is inside',
            'The whole database (customers, applications, bills, Khata, Cashbook, wallets, snippets, settings), '
                'customer documents and Document Studio files, and the keys that unlock them, plus the PIN.',
          ),
          point(
            Icons.enhanced_encryption_outlined,
            'How it is protected',
            'AES-256-GCM with a key made from your password (PBKDF2-SHA256, $kdfIterations rounds). Tampering or a '
                'cut-off file is detected when restoring.',
          ),
          point(
            Icons.help_outline,
            'Forgotten password',
            'Cannot be recovered by SmartDesk or anyone else. Without it the backup is useless.',
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
      ),
    );
  }
}
