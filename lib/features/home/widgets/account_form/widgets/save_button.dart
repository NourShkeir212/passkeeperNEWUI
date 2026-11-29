import 'package:flutter/material.dart';

import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/theme/app_tokens.dart';
import '../../../../../core/widgets/app_button.dart';
import '../../../../../l10n/app_localizations.dart';

/// Sticky footer with the save button.
class SaveButton extends StatelessWidget {
  final VoidCallback onPressed;
  final bool isLoading;
  const SaveButton({super.key, required this.onPressed, this.isLoading = false});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.md, AppSpacing.screen, AppSpacing.md),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(top: BorderSide(color: Theme.of(context).colorScheme.outlineVariant)),
      ),
      child: AppButton(
        label: l10n.accountFormSaveButton,
        icon: AppIcons.check,
        isLoading: isLoading,
        onPressed: onPressed,
      ),
    );
  }
}
