import 'dart:async';

import 'package:flutter/services.dart';

/// Copies text to the clipboard.
///
/// Sensitive values (passwords, secrets) are wiped from the clipboard after
/// [sensitiveClearDelay], but only while the clipboard still holds that same
/// value, so text the user copied later is never removed.
class ClipboardService {
  ClipboardService._();

  static const Duration sensitiveClearDelay = Duration(seconds: 30);
  static Timer? _clearTimer;

  static Future<void> copy(String text, {bool sensitive = false}) async {
    await Clipboard.setData(ClipboardData(text: text));
    HapticFeedback.selectionClick();

    _clearTimer?.cancel();
    if (!sensitive) return;

    _clearTimer = Timer(sensitiveClearDelay, () async {
      try {
        final current = await Clipboard.getData(Clipboard.kTextPlain);
        if (current?.text == text) {
          await Clipboard.setData(const ClipboardData(text: ''));
        }
      } catch (_) {
        // Clipboard access can fail while the app is in the background; ignore.
      }
    });
  }
}
