import 'package:flutter/material.dart';

import '../theme/app_icons.dart';
import '../theme/app_palette.dart';
import '../theme/app_tokens.dart';

enum AppSnackType { success, error, info }

/// Shows consistent floating feedback messages.
class AppSnackbar {
  AppSnackbar._();

  static void show(
    BuildContext context,
    String message, {
    AppSnackType type = AppSnackType.info,
    Duration duration = const Duration(seconds: 3),
  }) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;

    final palette = context.palette;
    final scheme = context.colors;
    final (IconData icon, Color accent) = switch (type) {
      AppSnackType.success => (AppIcons.check, palette.success),
      AppSnackType.error => (AppIcons.danger, palette.danger),
      AppSnackType.info => (AppIcons.info, scheme.inversePrimary),
    };

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: duration,
          content: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Icon(icon, size: 18, color: accent),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  message,
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                  style: context.textStyles.bodyMedium?.copyWith(
                    color: scheme.onInverseSurface,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
  }

  static void success(BuildContext context, String message) =>
      show(context, message, type: AppSnackType.success);

  static void error(BuildContext context, String message) =>
      show(context, message, type: AppSnackType.error, duration: const Duration(seconds: 4));

  static void info(BuildContext context, String message) =>
      show(context, message, type: AppSnackType.info);
}
