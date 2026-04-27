import 'package:flutter/foundation.dart';

class AppLogger {
  // Enabled in non-release builds by default. Use --dart-define or adjust as needed.
  static bool get enabled => !kReleaseMode;

  static void info(String message) {
    if (!enabled) return;
    // ignore: avoid_print
    debugPrint('[INFO] $message');
  }

  static void warn(String message) {
    if (!enabled) return;
    // ignore: avoid_print
    debugPrint('[WARN] $message');
  }

  static void error(String message) {
    if (!enabled) return;
    // ignore: avoid_print
    debugPrint('[ERROR] $message');
  }
}
