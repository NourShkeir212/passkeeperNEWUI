import 'package:flutter/material.dart';

import '../../../../../core/theme/app_palette.dart';
import '../../../../../core/theme/app_tokens.dart';
import '../../../../../core/utils/password_strength.dart';

/// Four-segment strength meter with a label.
class PasswordStrengthIndicator extends StatelessWidget {
  final double strength;

  /// When true the meter still shows (as empty) for an empty password.
  final bool showWhenEmpty;

  const PasswordStrengthIndicator({
    super.key,
    required this.strength,
    this.showWhenEmpty = false,
  });

  @override
  Widget build(BuildContext context) {
    if (strength == 0.0 && !showWhenEmpty) return const SizedBox.shrink();

    final color = PasswordStrength.color(context, strength);
    final filledSegments = (strength * 4).round();
    final track = context.colors.surfaceContainerHigh;

    return Row(
      children: [
        Expanded(
          child: Row(
            children: List.generate(4, (i) {
              return Expanded(
                child: AnimatedContainer(
                  duration: AppDurations.medium,
                  curve: AppDurations.curve,
                  height: 6,
                  margin: EdgeInsetsDirectional.only(end: i == 3 ? 0 : 6),
                  decoration: BoxDecoration(
                    color: i < filledSegments ? color : track,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                ),
              );
            }),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        AnimatedSwitcher(
          duration: AppDurations.fast,
          child: Text(
            strength == 0 ? '' : PasswordStrength.label(context, strength),
            key: ValueKey(filledSegments),
            style: context.textStyles.labelMedium?.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}
