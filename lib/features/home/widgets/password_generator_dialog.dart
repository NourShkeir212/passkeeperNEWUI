import 'package:flutter/material.dart';

import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_bottom_sheet.dart';
import '../../../core/widgets/app_button.dart';
import '../../../l10n/app_localizations.dart';
import '../../generator/widgets/password_generator_panel.dart';
import '../../generator/widgets/regenerate_button.dart';

/// Opens the generator as a bottom sheet. Resolves to the chosen password, or
/// `null` when dismissed.
Future<String?> showPasswordGeneratorSheet(BuildContext context) {
  return showAppBottomSheet<String>(
    context,
    builder: (_) => const PasswordGeneratorDialog(),
  );
}

/// The generator content used inside the account form.
class PasswordGeneratorDialog extends StatefulWidget {
  const PasswordGeneratorDialog({super.key});

  @override
  State<PasswordGeneratorDialog> createState() => _PasswordGeneratorDialogState();
}

class _PasswordGeneratorDialogState extends State<PasswordGeneratorDialog> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      minChildSize: 0.5,
      builder: (context, controller) => Column(
        children: [
          const SheetHandle(),
          SheetHeader(
            title: l10n.passwordGeneratorTitle,
            trailing: IconButton(
              icon: const Icon(AppIcons.close),
              tooltip: l10n.actionClose,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
          Expanded(
            child: ListView(
              controller: controller,
              padding: const EdgeInsets.fromLTRB(AppSpacing.screen, 0, AppSpacing.screen, AppSpacing.xxl),
              children: [
                PasswordGeneratorPanel(
                  onChanged: (_) {},
                  actionsBuilder: (context, password, regenerate) => Row(
                    children: [
                      RegenerateButton(onPressed: regenerate),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: AppButton(
                          label: l10n.passwordGeneratorUseButton,
                          icon: AppIcons.check,
                          onPressed: () => Navigator.of(context).pop(password),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
