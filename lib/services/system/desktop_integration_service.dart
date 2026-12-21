import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/errors/app_exception.dart';
import '../../core/platform/app_platform.dart';
import '../../core/providers/core_providers.dart';
import 'windows_powershell.dart';

/// OS shell integration: revealing files and creating shortcuts.
class DesktopIntegrationService {
  const DesktopIntegrationService(this._platform);

  final AppPlatform _platform;

  bool get canCreateDesktopShortcut => _platform.isWindows;

  /// Opens Explorer / Finder with [path] selected.
  Future<void> revealInFileManager(String path) async {
    final ProcessResult result;
    if (_platform.isWindows) {
      // explorer.exe returns 1 even on success, so the exit code is ignored.
      await Process.run('explorer.exe', ['/select,', path]);
      return;
    } else if (_platform.isMacOS) {
      result = await Process.run('/usr/bin/open', ['-R', path]);
    } else if (_platform.isLinux) {
      result = await Process.run('xdg-open', [File(path).parent.path]);
    } else {
      throw const UnsupportedPlatformException('Not supported on this platform');
    }
    if (result.exitCode != 0) throw AppException('Could not open the folder', cause: result.stderr);
  }

  /// Windows only: puts a shortcut to the running executable on the desktop.
  /// Uses the shell's real Desktop folder, which may be redirected to OneDrive.
  Future<void> createDesktopShortcut({required String name}) async {
    if (!_platform.isWindows) {
      throw const UnsupportedPlatformException('Desktop shortcuts are created by the installer on this platform');
    }
    const script = r'''
$ErrorActionPreference = 'Stop'
$desktop = [Environment]::GetFolderPath('Desktop')
$link = Join-Path $desktop ($env:CSC_NAME + '.lnk')
$shell = New-Object -ComObject WScript.Shell
$shortcut = $shell.CreateShortcut($link)
$shortcut.TargetPath = $env:CSC_TARGET
$shortcut.WorkingDirectory = Split-Path -Parent $env:CSC_TARGET
$shortcut.IconLocation = $env:CSC_TARGET + ',0'
$shortcut.Save()
''';
    final result = await runPowerShell(
      script,
      environment: {'CSC_NAME': name, 'CSC_TARGET': Platform.resolvedExecutable},
    );
    if (result.exitCode != 0) {
      throw AppException('Could not create the desktop shortcut', cause: result.stderr);
    }
  }
}

final desktopIntegrationProvider = Provider<DesktopIntegrationService>(
  (ref) => DesktopIntegrationService(ref.watch(appPlatformProvider)),
);
