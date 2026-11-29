import 'package:flutter/material.dart';

/// Typography scale of the design system.
///
/// The app uses the platform font (Roboto / Noto on Android, SF on iOS), which
/// ships with the OS. It renders Latin and Arabic text and needs no network
/// access. Release builds have no INTERNET permission, so fonts fetched at
/// runtime would never load there. To use a brand font, bundle it under
/// `assets/fonts`, declare it in `pubspec.yaml` and set [fontFamily].
class AppTextStyles {
  AppTextStyles._();

  static const String? fontFamily = null;

  /// Monospaced style for passwords and secrets.
  static const TextStyle mono = TextStyle(
    fontFamily: 'monospace',
    fontFamilyFallback: ['RobotoMono', 'Menlo', 'Courier'],
    letterSpacing: 0.6,
  );

  static TextTheme textTheme({
    required Color primary,
    required Color secondary,
  }) {
    TextStyle style(double size, FontWeight weight, double height,
            {double spacing = 0, Color? color}) =>
        TextStyle(
          fontFamily: fontFamily,
          fontSize: size,
          fontWeight: weight,
          height: height,
          letterSpacing: spacing,
          color: color ?? primary,
        );

    return TextTheme(
      displaySmall: style(34, FontWeight.w800, 1.15, spacing: -0.8),
      headlineLarge: style(30, FontWeight.w800, 1.2, spacing: -0.6),
      headlineMedium: style(26, FontWeight.w700, 1.22, spacing: -0.4),
      headlineSmall: style(22, FontWeight.w700, 1.27, spacing: -0.2),
      titleLarge: style(18, FontWeight.w700, 1.33, spacing: -0.1),
      titleMedium: style(16, FontWeight.w600, 1.4),
      titleSmall: style(14, FontWeight.w600, 1.4),
      bodyLarge: style(16, FontWeight.w400, 1.5),
      bodyMedium: style(14, FontWeight.w400, 1.45),
      bodySmall: style(12.5, FontWeight.w400, 1.4, color: secondary),
      labelLarge: style(14, FontWeight.w600, 1.3, spacing: 0.1),
      labelMedium: style(12.5, FontWeight.w600, 1.3, spacing: 0.2, color: secondary),
      labelSmall: style(11, FontWeight.w700, 1.3, spacing: 0.6, color: secondary),
    );
  }
}
