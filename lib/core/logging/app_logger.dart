import 'package:flutter/foundation.dart';
import 'package:logging/logging.dart';

/// Configures `package:logging`. Call once at startup.
///
/// Use `Logger('FeatureName')` in each module. Never log secrets, PINs,
/// file contents or personal data of customers.
void configureLogging() {
  Logger.root.level = kReleaseMode ? Level.INFO : Level.ALL;
  Logger.root.onRecord.listen((record) {
    final buffer = StringBuffer()..write('[${record.level.name}] ${record.loggerName}: ${record.message}');
    if (record.error != null) buffer.write(' | ${record.error}');
    debugPrint(buffer.toString());
    if (record.stackTrace != null && record.level >= Level.SEVERE) {
      debugPrintStack(stackTrace: record.stackTrace);
    }
  });
}
