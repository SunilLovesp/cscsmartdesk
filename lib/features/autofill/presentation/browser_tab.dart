import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/app_messenger.dart';
import '../../../widgets/ui_bits.dart';
import '../../license/data/license_controller.dart';
import '../../license/domain/entitlements.dart';
import '../../settings/presentation/settings_controller.dart';
import 'bridge_controller.dart';

/// Files of the companion extension, bundled as assets.
const extensionFiles = [
  'manifest.json',
  'background.js',
  'fill.js',
  'popup.html',
  'popup.css',
  'popup.js',
  'icons/icon16.png',
  'icons/icon48.png',
  'icons/icon128.png',
];

/// Writes the extension into a "SmartDesk Form Assistant" folder inside [folder].
Future<String> exportExtension(String folder) async {
  final dir = Directory(p.join(folder, 'SmartDesk Form Assistant'));
  for (final f in extensionFiles) {
    final data = await rootBundle.load('assets/browser_extension/$f');
    final out = File(p.join(dir.path, f));
    await out.parent.create(recursive: true);
    await out.writeAsBytes(data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes));
  }
  return dir.path;
}

class BrowserTab extends ConsumerStatefulWidget {
  const BrowserTab({super.key});

  @override
  ConsumerState<BrowserTab> createState() => _BrowserTabState();
}

class _BrowserTabState extends ConsumerState<BrowserTab> {
  Timer? _countdown;
  int _secondsLeft = 0;

  @override
  void dispose() {
    _countdown?.cancel();
    super.dispose();
  }

  void _startPairing() {
    ref.read(bridgeProvider.notifier).startPairing();
    _secondsLeft = 300;
    _countdown?.cancel();
    _countdown = Timer.periodic(const Duration(seconds: 1), (t) async {
      setState(() => _secondsLeft--);
      // Pick up a new pairing as soon as it happens.
      if (_secondsLeft % 2 == 0) await ref.read(bridgeProvider.notifier).refreshPairings();
      if (_secondsLeft <= 0) {
        t.cancel();
        await ref.read(bridgeProvider.notifier).finishPairing();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final included = ref.watch(licenseProvider.select((s) => s.allows(browserExtensionTier)));
    final enabled = included && ref.watch(settingsControllerProvider.select((s) => s.browserBridgeEnabled));
    final status = ref.watch(bridgeProvider);
    final c = ref.read(bridgeProvider.notifier);
    ref.listen(bridgeProvider.select((s) => s.pairings.length), (before, after) {
      if ((before ?? 0) < after && _secondsLeft > 0) {
        _countdown?.cancel();
        setState(() => _secondsLeft = 0);
        c.finishPairing();
        showAppMessage('Browser paired');
      }
    });

    return ListView(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: Text('Browser link', style: theme.textTheme.titleMedium)),
                        Switch(value: enabled, onChanged: included ? c.setEnabled : null),
                      ],
                    ),
                    if (!included)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          'Filling forms through the browser extension is part of the Premium plan. Copying values '
                          'from the Fill tab works on every plan with Auto-Fill.',
                          style: TextStyle(color: theme.colorScheme.error),
                        ),
                      ),
                    Text(
                      'Lets the SmartDesk extension in Chrome or Edge on this computer read the form you are filling, so it '
                      'can put values into the portal. Only on this computer; only the active form; only paired browsers.',
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    if (enabled)
                      status.error != null
                          ? StatusPill('Could not start: ${status.error}', tone: PillTone.danger)
                          : StatusPill(
                              status.running ? 'Running on 127.0.0.1:${status.port}' : 'Starting…',
                              tone: status.running ? PillTone.success : PillTone.info,
                            ),
                    const Divider(height: AppSpacing.xxl),
                    Row(
                      children: [
                        Expanded(child: Text('Paired browsers', style: theme.textTheme.titleSmall)),
                        FilledButton.tonalIcon(
                          onPressed: status.running && _secondsLeft <= 0 ? _startPairing : null,
                          icon: const Icon(Icons.link, size: 18),
                          label: const Text('Pair a browser'),
                        ),
                      ],
                    ),
                    if (status.pairingCode != null && _secondsLeft > 0) ...[
                      const SizedBox(height: AppSpacing.md),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        decoration: BoxDecoration(
                          color: context.appColors.infoContainer,
                          borderRadius: AppRadius.mdAll,
                        ),
                        child: Column(
                          children: [
                            Text('Enter this code in the extension', style: theme.textTheme.bodySmall),
                            const SizedBox(height: AppSpacing.xs),
                            SelectableText(
                              status.pairingCode!,
                              style: theme.textTheme.displaySmall?.copyWith(
                                letterSpacing: 8,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              'Valid for ${_secondsLeft ~/ 60}:${(_secondsLeft % 60).toString().padLeft(2, '0')} · single use',
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.sm),
                    if (status.pairings.isEmpty)
                      Text('None yet.', style: theme.textTheme.bodySmall)
                    else
                      for (final b in status.pairings)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.public),
                          title: Text(b.name),
                          subtitle: Text('Paired ${MaterialLocalizations.of(context).formatShortDate(b.createdAt)}'),
                          trailing: TextButton(onPressed: () => c.revoke(b.id), child: const Text('Revoke')),
                        ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.lg),
            Expanded(
              child: AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Install the extension', style: theme.textTheme.titleMedium),
                    const SizedBox(height: AppSpacing.md),
                    FilledButton.icon(
                      onPressed: () async {
                        final uri = await FilePicker.pickDirectory(
                          dialogTitle: 'Choose where to save the extension folder',
                        );
                        if (uri == null) return;
                        try {
                          final path = await exportExtension(uri.toFilePath());
                          showAppMessage('Extension saved to $path');
                        } catch (e) {
                          showAppMessage('$e', error: true);
                        }
                      },
                      icon: const Icon(Icons.download, size: 18),
                      label: const Text('Save extension folder…'),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    for (final (n, step) in [
                      ('1', 'Save the extension folder (button above) somewhere permanent, e.g. Documents.'),
                      ('2', 'Chrome: open chrome://extensions — Edge: open edge://extensions.'),
                      (
                        '3',
                        'Turn on "Developer mode", choose "Load unpacked", and select the "SmartDesk Form Assistant" folder.',
                      ),
                      ('4', 'Pin the extension, click it, and enter the pairing code from this page.'),
                    ])
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CircleAvatar(radius: 10, child: Text(n, style: theme.textTheme.labelSmall)),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(child: Text(step, style: theme.textTheme.bodyMedium)),
                          ],
                        ),
                      ),
                    const Divider(height: AppSpacing.xl),
                    Text('Using it', style: theme.textTheme.titleSmall),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      '• Start a form in "Fill a form".\n'
                      '• On the portal, click a field, then click Fill in the extension, or press Alt+Shift+F to fill fields in order.\n'
                      '• "Fill matching fields" fills fields that have a selector in the template.\n'
                      '• Check everything, solve any CAPTCHA/OTP yourself, and submit yourself.',
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: context.appColors.successContainer,
                        borderRadius: AppRadius.mdAll,
                      ),
                      child: Text(
                        'The extension never submits forms and refuses password, OTP, PIN and CAPTCHA fields. It cannot '
                        'read your customer list, only the form you are filling, while you share it.',
                        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
