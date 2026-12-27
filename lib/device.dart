import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Calls into MainActivity.kt (Android).
abstract final class Device {
  static const _channel = MethodChannel('kyedae/device');
  static const _feedbackKey = 'tap_feedback';

  /// Returns where the file went, or null if the person cancelled.
  static Future<String?> saveToDownloads(String name, String text) =>
      _channel.invokeMethod<String>(
          'saveToDownloads', {'name': name, 'text': text});

  /// Returns the chosen file's text, or null if the person cancelled.
  static Future<String?> pickFile() =>
      _channel.invokeMethod<String>('pickFile');

  /// Opens Android's share sheet.
  static Future<void> share(String text) =>
      _channel.invokeMethod<void>('share', {'text': text});

  static Future<bool> feedbackEnabled() async =>
      (await SharedPreferences.getInstance()).getBool(_feedbackKey) ?? true;

  /// Vibration and tap sounds, for the whole app.
  static Future<void> setFeedback(bool enabled) async {
    await (await SharedPreferences.getInstance())
        .setBool(_feedbackKey, enabled);
    await applyFeedback();
  }

  static Future<void> applyFeedback() async {
    try {
      await _channel.invokeMethod<void>(
          'setFeedback', {'enabled': await feedbackEnabled()});
    } on MissingPluginException {
      // Only Android has the switch.
    }
  }
}

/// Adds a short vibration to a tap. A disabled (null) action stays disabled.
VoidCallback? buzz(VoidCallback? action) => action == null
    ? null
    : () {
        HapticFeedback.lightImpact();
        action();
      };
