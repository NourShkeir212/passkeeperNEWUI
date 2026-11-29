import 'package:flutter/material.dart';

import '../theme/app_palette.dart';
import '../theme/app_tokens.dart';

enum AppButtonVariant { primary, tonal, outline, ghost, danger }

/// The standard button of the design system.
///
/// It has a fixed height, keeps its width while loading and supports a
/// leading icon. Pick the visual weight with [variant].
class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final bool expand;
  final AppButtonVariant variant;
  final Color? color;

  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.expand = true,
    this.variant = AppButtonVariant.primary,
    this.color,
  });

  const AppButton.tonal({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.expand = true,
    this.color,
  }) : variant = AppButtonVariant.tonal;

  const AppButton.outline({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.expand = true,
    this.color,
  }) : variant = AppButtonVariant.outline;

  const AppButton.ghost({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.expand = false,
    this.color,
  }) : variant = AppButtonVariant.ghost;

  const AppButton.danger({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.expand = true,
    this.color,
  }) : variant = AppButtonVariant.danger;

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    final palette = context.palette;

    late final Color background;
    late final Color foreground;
    BorderSide? side;

    switch (variant) {
      case AppButtonVariant.primary:
        background = color ?? scheme.primary;
        foreground = color != null
            ? (ThemeData.estimateBrightnessForColor(color!) == Brightness.dark
                ? Colors.white
                : Colors.black)
            : scheme.onPrimary;
      case AppButtonVariant.tonal:
        background = (color ?? scheme.primary).withValues(alpha: context.isDark ? 0.16 : 0.10);
        foreground = color ?? scheme.primary;
      case AppButtonVariant.outline:
        background = Colors.transparent;
        foreground = color ?? palette.textPrimary;
        side = BorderSide(color: color?.withValues(alpha: 0.5) ?? scheme.outline);
      case AppButtonVariant.ghost:
        background = Colors.transparent;
        foreground = color ?? scheme.primary;
      case AppButtonVariant.danger:
        background = color ?? palette.danger;
        foreground = Colors.white;
    }

    final enabled = onPressed != null && !isLoading;

    final style = ButtonStyle(
      elevation: const WidgetStatePropertyAll(0),
      minimumSize: WidgetStatePropertyAll(Size(expand ? double.infinity : 64,
          variant == AppButtonVariant.ghost ? 44 : 52)),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      ),
      shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: AppRadius.mdAll)),
      side: side == null ? null : WidgetStatePropertyAll(side),
      backgroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled) && background != Colors.transparent) {
          return background.withValues(alpha: isLoading ? 0.85 : 0.38);
        }
        return background;
      }),
      foregroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return foreground.withValues(alpha: isLoading ? 1 : 0.6);
        }
        return foreground;
      }),
      overlayColor: WidgetStatePropertyAll(foreground.withValues(alpha: 0.08)),
      textStyle: WidgetStatePropertyAll(
        context.textStyles.labelLarge?.copyWith(fontSize: 15, fontWeight: FontWeight.w700),
      ),
    );

    final child = AnimatedSwitcher(
      duration: AppDurations.fast,
      child: isLoading
          ? SizedBox(
              key: const ValueKey('loading'),
              height: 22,
              width: 22,
              child: CircularProgressIndicator(strokeWidth: 2.4, color: foreground),
            )
          : Row(
              key: const ValueKey('label'),
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 20),
                  const SizedBox(width: AppSpacing.sm),
                ],
                Flexible(
                  child: Text(label, overflow: TextOverflow.ellipsis, maxLines: 1),
                ),
              ],
            ),
    );

    return TextButton(
      onPressed: enabled ? onPressed : null,
      style: style,
      child: child,
    );
  }
}
