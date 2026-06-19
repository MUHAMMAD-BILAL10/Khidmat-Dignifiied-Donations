import 'package:flutter/services.dart';

/// Utility class for haptic feedback
class HapticUtils {
  /// Light impact - for subtle interactions (toggle switches, selections)
  static void lightImpact() {
    HapticFeedback.lightImpact();
  }

  /// Medium impact - for button taps
  static void mediumImpact() {
    HapticFeedback.mediumImpact();
  }

  /// Heavy impact - for important actions (submit, delete)
  static void heavyImpact() {
    HapticFeedback.heavyImpact();
  }

  /// Selection click - for picker/scroll selections
  static void selectionClick() {
    HapticFeedback.selectionClick();
  }

  /// Vibrate - for errors or alerts
  static void vibrate() {
    HapticFeedback.vibrate();
  }

  /// Success feedback - light double tap pattern
  static Future<void> success() async {
    HapticFeedback.lightImpact();
    await Future.delayed(const Duration(milliseconds: 100));
    HapticFeedback.lightImpact();
  }

  /// Error feedback - heavy vibration
  static void error() {
    HapticFeedback.heavyImpact();
  }
}
