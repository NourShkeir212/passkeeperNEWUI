import 'package:flutter/material.dart';

/// Raw colour tokens of the PassKeeper design system.
///
/// Widgets should not read these directly. Use `Theme.of(context).colorScheme`
/// or the [AppPalette] theme extension (`context.palette`), so that every
/// screen adapts to light and dark mode automatically.
class AppColors {
  AppColors._();

  // --- BRAND ---
  /// The original PassKeeper indigo.
  static const Color brandIndigo = Color(0xFF2D2D82);
  static const Color brandIndigoBright = Color(0xFF4545C9);

  /// The original PassKeeper cyan.
  static const Color brandCyan = Color(0xFF41CFD7);
  static const Color gold = Color(0xFFFFC107);
  static const Color white = Colors.white;

  // --- LIGHT ---
  static const Color lightBackground = Color(0xFFF4F5FA);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceContainer = Color(0xFFEEF0F6);
  static const Color lightSurfaceContainerHigh = Color(0xFFE6E9F2);
  static const Color lightOutline = Color(0xFFDCE0EB);
  static const Color lightOutlineVariant = Color(0xFFE9ECF3);
  static const Color lightText = Color(0xFF14152B);
  static const Color lightTextSecondary = Color(0xFF5D6280);
  static const Color lightTextTertiary = Color(0xFF9195AE);

  static const Color lightPrimary = Color(0xFF3535A6);
  static const Color lightOnPrimary = Color(0xFFFFFFFF);
  static const Color lightPrimaryContainer = Color(0xFFE5E5FA);
  static const Color lightOnPrimaryContainer = Color(0xFF1C1C66);
  static const Color lightSecondary = Color(0xFF0E9AA4);
  static const Color lightSecondaryContainer = Color(0xFFD5F5F7);
  static const Color lightOnSecondaryContainer = Color(0xFF00474D);

  // --- DARK ---
  static const Color darkBackground = Color(0xFF0A0B12);
  static const Color darkSurface = Color(0xFF12141F);
  static const Color darkSurfaceContainer = Color(0xFF191C2A);
  static const Color darkSurfaceContainerHigh = Color(0xFF222638);
  static const Color darkOutline = Color(0xFF2C3147);
  static const Color darkOutlineVariant = Color(0xFF1F2335);
  static const Color darkText = Color(0xFFF1F2F8);
  static const Color darkTextSecondary = Color(0xFFA3A7C0);
  static const Color darkTextTertiary = Color(0xFF6F7391);

  static const Color darkPrimary = Color(0xFF5CD5DC);
  static const Color darkOnPrimary = Color(0xFF00363B);
  static const Color darkPrimaryContainer = Color(0xFF103A42);
  static const Color darkOnPrimaryContainer = Color(0xFFA6F1F5);
  static const Color darkSecondary = Color(0xFF9EA0FF);
  static const Color darkSecondaryContainer = Color(0xFF26275E);
  static const Color darkOnSecondaryContainer = Color(0xFFDCDCFF);

  // --- SEMANTIC ---
  static const Color successLight = Color(0xFF15803D);
  static const Color successDark = Color(0xFF34D399);
  static const Color warningLight = Color(0xFFB45309);
  static const Color warningDark = Color(0xFFFBBF24);
  static const Color dangerLight = Color(0xFFD92D3A);
  static const Color dangerDark = Color(0xFFFF6B6E);
  static const Color infoLight = Color(0xFF2563EB);
  static const Color infoDark = Color(0xFF7AA7FF);

  /// Colours used for service avatars. Picked deterministically from the
  /// service name so the same service always gets the same colour.
  static const List<Color> avatarPalette = [
    Color(0xFF4F46E5),
    Color(0xFF0891B2),
    Color(0xFF059669),
    Color(0xFFD97706),
    Color(0xFFDC2626),
    Color(0xFFDB2777),
    Color(0xFF7C3AED),
    Color(0xFF2563EB),
    Color(0xFF0D9488),
    Color(0xFF65A30D),
    Color(0xFFEA580C),
    Color(0xFF9333EA),
  ];
}
