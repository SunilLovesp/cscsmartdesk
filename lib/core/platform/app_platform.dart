import 'package:flutter/foundation.dart';

/// The desktop platforms this app targets.
enum DesktopPlatform { windows, macos, linux, unsupported }

/// Single source of truth for platform checks.
///
/// Shared code asks *capability* questions ("can we scan?") here rather than
/// checking `Platform.isWindows` inline, so platform-specific behaviour stays
/// in the platform service implementations.
class AppPlatform {
  const AppPlatform(this.current);

  /// Uses Flutter's [defaultTargetPlatform], which matches the host OS in
  /// desktop builds and can be overridden in widget tests to exercise
  /// Windows and macOS behaviour from any machine.
  factory AppPlatform.detect() {
    if (kIsWeb) return const AppPlatform(DesktopPlatform.unsupported);
    return AppPlatform(switch (defaultTargetPlatform) {
      TargetPlatform.windows => DesktopPlatform.windows,
      TargetPlatform.macOS => DesktopPlatform.macos,
      TargetPlatform.linux => DesktopPlatform.linux,
      _ => DesktopPlatform.unsupported,
    });
  }

  final DesktopPlatform current;

  bool get isWindows => current == DesktopPlatform.windows;
  bool get isMacOS => current == DesktopPlatform.macos;
  bool get isLinux => current == DesktopPlatform.linux;

  /// macOS uses ⌘ as the primary shortcut modifier; everything else uses Ctrl.
  bool get usesMetaModifier => isMacOS;

  /// Human-readable label for the primary modifier, for tooltips and menus.
  String get primaryModifierLabel => usesMetaModifier ? '⌘' : 'Ctrl+';

  /// macOS shows app commands in the system menu bar.
  bool get hasNativeMenuBar => isMacOS;

  String get displayName => switch (current) {
    DesktopPlatform.windows => 'Windows',
    DesktopPlatform.macos => 'macOS',
    DesktopPlatform.linux => 'Linux',
    DesktopPlatform.unsupported => 'Unsupported',
  };
}
