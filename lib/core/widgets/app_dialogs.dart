import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_icons.dart';
import '../theme/app_palette.dart';
import '../theme/app_tokens.dart';
import 'app_button.dart';

/// Shows a confirmation dialog in the design-system style.
///
/// Resolves to `true` only when the user taps the confirm button.
Future<bool> showAppConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  String? cancelLabel,
  bool destructive = false,
  IconData? icon,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => _AppDialog(
      title: title,
      message: message,
      icon: icon ?? (destructive ? AppIcons.danger : AppIcons.info),
      tone: destructive ? _DialogTone.danger : _DialogTone.neutral,
      actions: [
        Expanded(
          child: AppButton.outline(
            label: cancelLabel ?? AppLocalizations.of(dialogContext)!.dialogCancel,
            onPressed: () => Navigator.of(dialogContext).pop(false),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: destructive
              ? AppButton.danger(
                  label: confirmLabel,
                  onPressed: () => Navigator.of(dialogContext).pop(true),
                )
              : AppButton(
                  label: confirmLabel,
                  onPressed: () => Navigator.of(dialogContext).pop(true),
                ),
        ),
      ],
    ),
  );
  return result ?? false;
}

/// Shows an informational dialog with a single acknowledge button.
Future<void> showAppInfoDialog(
  BuildContext context, {
  required String title,
  required String message,
  String? buttonLabel,
  IconData icon = AppIcons.info,
  bool warning = false,
}) {
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => _AppDialog(
      title: title,
      message: message,
      icon: icon,
      tone: warning ? _DialogTone.warning : _DialogTone.neutral,
      actions: [
        Expanded(
          child: AppButton(
            label: buttonLabel ?? AppLocalizations.of(dialogContext)!.dialogOk,
            onPressed: () => Navigator.of(dialogContext).pop(),
          ),
        ),
      ],
    ),
  );
}

/// Shows a non-dismissible progress dialog. Close it with
/// `Navigator.of(context).pop()` once the work is done.
void showAppProgressDialog(BuildContext context, {required String message}) {
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => PopScope(
      canPop: false,
      child: Dialog(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          child: Row(
            children: [
              const SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(strokeWidth: 3),
              ),
              const SizedBox(width: AppSpacing.xl),
              Expanded(child: Text(message, style: context.textStyles.titleSmall)),
            ],
          ),
        ),
      ),
    ),
  );
}

enum _DialogTone { neutral, warning, danger }

class _AppDialog extends StatelessWidget {
  final String title;
  final String message;
  final IconData icon;
  final _DialogTone tone;
  final List<Widget> actions;

  const _AppDialog({
    required this.title,
    required this.message,
    required this.icon,
    required this.tone,
    required this.actions,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final accent = switch (tone) {
      _DialogTone.danger => palette.danger,
      _DialogTone.warning => palette.warning,
      _DialogTone.neutral => context.colors.primary,
    };

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: accent, size: 28),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                title,
                textAlign: TextAlign.center,
                style: context.textStyles.titleLarge,
              ),
              const SizedBox(height: AppSpacing.sm),
              Flexible(
                child: SingleChildScrollView(
                  child: Text(
                    message,
                    textAlign: TextAlign.center,
                    style: context.textStyles.bodyMedium?.copyWith(color: palette.textSecondary),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
              Row(children: actions),
            ],
          ),
        ),
      ),
    );
  }
}
