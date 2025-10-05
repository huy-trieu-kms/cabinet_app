import 'package:flutter/foundation.dart';
import 'package:logging/logging.dart';

final Logger logger = Logger('CabinetApp');

bool _loggingInitialized = false;

void setupLogging() {
  if (_loggingInitialized) return; // prevent duplicate subscriptions
  _loggingInitialized = true;

  Logger.root.level = Level.ALL;
  Logger.root.onRecord.listen((record) {
    // DO NOT call logger.log() here — just output.
    debugPrint(
      '${record.level.name.padRight(7)} '
      '${record.time.toIso8601String()} '
      '[${record.loggerName}] ${record.message}',
    );
    if (record.error != null) debugPrint('  error: ${record.error}');
    if (record.stackTrace != null) debugPrint('  stack: ${record.stackTrace}');
  });
}
