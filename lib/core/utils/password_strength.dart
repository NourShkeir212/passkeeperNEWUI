import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_palette.dart';

/// Password strength scoring, shared by the account form, the generator and
/// the vault health summary.
///
/// The score is the algorithm the app always used: 0.25 each for length >= 8,
/// mixed case, a digit and a symbol.
class PasswordStrength {
  PasswordStrength._();

  static double score(String password) {
    if (password.isEmpty) return 0.0;
    double score = 0;
    if (password.length >= 8) score += 0.25;
    if (RegExp(r'[a-z]').hasMatch(password) && RegExp(r'[A-Z]').hasMatch(password)) {
      score += 0.25;
    }
    if (RegExp(r'[0-9]').hasMatch(password)) score += 0.25;
    if (RegExp(r'[^a-zA-Z0-9]').hasMatch(password)) score += 0.25;
    return score;
  }

  /// A password counts as weak when it scores below 0.75 (labelled
  /// "Weak" or "Medium").
  static bool isWeak(String password) => score(password) < 0.75;

  static Color color(BuildContext context, double score) {
    final palette = context.palette;
    if (score < 0.5) return palette.danger;
    if (score < 0.75) return palette.warning;
    if (score < 1.0) return Color.lerp(palette.warning, palette.success, 0.6)!;
    return palette.success;
  }

  static String label(BuildContext context, double score) {
    final l10n = AppLocalizations.of(context)!;
    if (score < 0.5) return l10n.passwordGeneratorWeak;
    if (score < 0.75) return l10n.passwordGeneratorMedium;
    if (score < 1.0) return l10n.passwordGeneratorStrong;
    return l10n.passwordGeneratorVeryStrong;
  }
}
