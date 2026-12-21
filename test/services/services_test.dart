import 'dart:convert';

import 'package:cscsmartdesk/core/platform/app_platform.dart';
import 'package:cscsmartdesk/core/shortcuts/app_commands.dart';
import 'package:cscsmartdesk/services/imaging/image_service.dart';
import 'package:cscsmartdesk/services/pdf/pdf_service.dart';
import 'package:cscsmartdesk/services/system/windows_powershell.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

void main() {
  test('PowerShell -EncodedCommand is base64 UTF-16LE', () {
    // Reference: [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes('exit 2'))
    expect(encodePowerShellCommand('exit 2'), 'ZQB4AGkAdAAgADIA');
    expect(utf8.decode(base64Decode(encodePowerShellCommand('ab')).where((b) => b != 0).toList()), 'ab');
  });

  test('image resize fits within bounds, keeps aspect, never upscales', () {
    final src = Uint8List.fromList(img.encodePng(img.Image(width: 400, height: 200)));
    final out = img.decodeImage(ImageService.resizeSync(ResizeRequest(bytes: src, maxWidth: 100)))!;
    expect((out.width, out.height), (100, 50));

    final same = img.decodeImage(ImageService.resizeSync(ResizeRequest(bytes: src, maxWidth: 1000)))!;
    expect((same.width, same.height), (400, 200));
  });

  test('images are wrapped into a PDF', () async {
    final png = Uint8List.fromList(img.encodePng(img.Image(width: 10, height: 10)));
    final pdf = await PdfService().imagesToPdf([png, png]);
    expect(latin1.decode(pdf.sublist(0, 5)), '%PDF-');
  });

  test('shortcuts use Cmd on macOS and Ctrl on Windows', () {
    final cmd = AppCommand(
      id: 'import',
      label: 'Import',
      group: CommandGroup.file,
      key: LogicalKeyboardKey.keyO,
      onInvoke: () {},
    );
    final themeCmd = AppCommand(
      id: 'theme',
      label: 'Theme',
      group: CommandGroup.view,
      key: LogicalKeyboardKey.keyD,
      shift: true,
      onInvoke: () {},
    );
    const mac = AppPlatform(DesktopPlatform.macos);
    const win = AppPlatform(DesktopPlatform.windows);

    expect(cmd.activator(mac)!.meta, isTrue);
    expect(cmd.activator(mac)!.control, isFalse);
    expect(cmd.activator(win)!.control, isTrue);
    expect(cmd.activator(win)!.meta, isFalse);
    expect(cmd.shortcutLabel(mac), '⌘O');
    expect(cmd.shortcutLabel(win), 'Ctrl+O');
    expect(themeCmd.shortcutLabel(mac), '⇧⌘D');
    expect(themeCmd.shortcutLabel(win), 'Ctrl+Shift+D');
    expect(themeCmd.activator(win)!.shift, isTrue);
  });
}
