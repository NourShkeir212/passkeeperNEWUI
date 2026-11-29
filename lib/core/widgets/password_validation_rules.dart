import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_icons.dart';
import '../theme/app_palette.dart';
import '../theme/app_tokens.dart';

/// Live checklist of the master-password rules.
class PasswordValidationRules extends StatelessWidget {
  final bool hasMinLength;
  final bool hasLetter;
  final bool hasDigit;
  final bool hasSpecialChar;
  final bool isChange;

  const PasswordValidationRules({
    super.key,
    required this.hasMinLength,
    required this.hasLetter,
    required this.hasDigit,
    this.isChange = false,
    required this.hasSpecialChar,
  });

  @override
  Widget build(BuildContext context) {
    // Show the rules once the user starts typing (always on the change screen).
    final visible = isChange || hasMinLength || hasLetter || hasDigit || hasSpecialChar;
    if (!visible) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: context.colors.surfaceContainer.withValues(alpha: 0.6),
        borderRadius: AppRadius.mdAll,
      ),
      child: Column(
        children: [
          _ValidationRuleItem(text: l10n.signUpScreenPasswordRuleLength, isValid: hasMinLength),
          _ValidationRuleItem(text: l10n.signUpScreenPasswordRuleLetters, isValid: hasLetter),
          _ValidationRuleItem(text: l10n.signUpScreenPasswordRuleNumbers, isValid: hasDigit),
          _ValidationRuleItem(text: l10n.signUpScreenPasswordRuleSpecial, isValid: hasSpecialChar),
        ],
      ),
    ).animate().fadeIn(duration: AppDurations.slow).slideY(begin: -0.05);
  }
}

class _ValidationRuleItem extends StatelessWidget {
  final String text;
  final bool isValid;
  const _ValidationRuleItem({required this.text, required this.isValid});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final color = isValid ? palette.success : palette.textTertiary;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          AnimatedSwitcher(
            duration: AppDurations.fast,
            transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
            child: Icon(
              isValid ? AppIcons.check : Icons.circle_outlined,
              key: ValueKey(isValid),
              color: color,
              size: 18,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Flexible(
            child: AnimatedDefaultTextStyle(
              duration: AppDurations.fast,
              style: context.textStyles.bodySmall!.copyWith(
                color: isValid ? palette.textPrimary : palette.textSecondary,
                fontWeight: isValid ? FontWeight.w600 : FontWeight.w400,
              ),
              child: Text(text, maxLines: 2, overflow: TextOverflow.ellipsis),
            ),
          ),
        ],
      ),
    );
  }
}
