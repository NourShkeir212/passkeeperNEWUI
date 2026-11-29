import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Design-system colours that Material's [ColorScheme] has no slot for
/// (success/warning states, text emphasis levels, card shadows, gradients).
///
/// Access it with `context.palette`.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  final Color success;
  final Color successContainer;
  final Color warning;
  final Color warningContainer;
  final Color danger;
  final Color dangerContainer;
  final Color info;
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;
  final Color cardBorder;
  final List<BoxShadow> cardShadow;
  final Gradient brandGradient;

  const AppPalette({
    required this.success,
    required this.successContainer,
    required this.warning,
    required this.warningContainer,
    required this.danger,
    required this.dangerContainer,
    required this.info,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.cardBorder,
    required this.cardShadow,
    required this.brandGradient,
  });

  static final AppPalette light = AppPalette(
    success: AppColors.successLight,
    successContainer: AppColors.successLight.withValues(alpha: 0.10),
    warning: AppColors.warningLight,
    warningContainer: AppColors.warningLight.withValues(alpha: 0.10),
    danger: AppColors.dangerLight,
    dangerContainer: AppColors.dangerLight.withValues(alpha: 0.10),
    info: AppColors.infoLight,
    textPrimary: AppColors.lightText,
    textSecondary: AppColors.lightTextSecondary,
    textTertiary: AppColors.lightTextTertiary,
    cardBorder: AppColors.lightOutlineVariant,
    cardShadow: [
      BoxShadow(
        color: const Color(0xFF1B1F3B).withValues(alpha: 0.05),
        blurRadius: 16,
        offset: const Offset(0, 4),
      ),
      BoxShadow(
        color: const Color(0xFF1B1F3B).withValues(alpha: 0.03),
        blurRadius: 2,
        offset: const Offset(0, 1),
      ),
    ],
    brandGradient: const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [AppColors.brandIndigo, AppColors.brandIndigoBright, Color(0xFF2A9FC1)],
    ),
  );

  static final AppPalette dark = AppPalette(
    success: AppColors.successDark,
    successContainer: AppColors.successDark.withValues(alpha: 0.14),
    warning: AppColors.warningDark,
    warningContainer: AppColors.warningDark.withValues(alpha: 0.14),
    danger: AppColors.dangerDark,
    dangerContainer: AppColors.dangerDark.withValues(alpha: 0.14),
    info: AppColors.infoDark,
    textPrimary: AppColors.darkText,
    textSecondary: AppColors.darkTextSecondary,
    textTertiary: AppColors.darkTextTertiary,
    cardBorder: AppColors.darkOutlineVariant,
    cardShadow: const [],
    brandGradient: const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF1E1E5C), Color(0xFF2B2B8A), Color(0xFF136B7A)],
    ),
  );

  @override
  AppPalette copyWith({
    Color? success,
    Color? successContainer,
    Color? warning,
    Color? warningContainer,
    Color? danger,
    Color? dangerContainer,
    Color? info,
    Color? textPrimary,
    Color? textSecondary,
    Color? textTertiary,
    Color? cardBorder,
    List<BoxShadow>? cardShadow,
    Gradient? brandGradient,
  }) {
    return AppPalette(
      success: success ?? this.success,
      successContainer: successContainer ?? this.successContainer,
      warning: warning ?? this.warning,
      warningContainer: warningContainer ?? this.warningContainer,
      danger: danger ?? this.danger,
      dangerContainer: dangerContainer ?? this.dangerContainer,
      info: info ?? this.info,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textTertiary: textTertiary ?? this.textTertiary,
      cardBorder: cardBorder ?? this.cardBorder,
      cardShadow: cardShadow ?? this.cardShadow,
      brandGradient: brandGradient ?? this.brandGradient,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      success: Color.lerp(success, other.success, t)!,
      successContainer: Color.lerp(successContainer, other.successContainer, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningContainer: Color.lerp(warningContainer, other.warningContainer, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      dangerContainer: Color.lerp(dangerContainer, other.dangerContainer, t)!,
      info: Color.lerp(info, other.info, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textTertiary: Color.lerp(textTertiary, other.textTertiary, t)!,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
      cardShadow: t < 0.5 ? cardShadow : other.cardShadow,
      brandGradient: Gradient.lerp(brandGradient, other.brandGradient, t)!,
    );
  }
}

extension AppThemeContext on BuildContext {
  ThemeData get theme => Theme.of(this);
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get textStyles => Theme.of(this).textTheme;
  AppPalette get palette => Theme.of(this).extension<AppPalette>()!;
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
}
