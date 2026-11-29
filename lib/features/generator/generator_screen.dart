import 'package:flutter/material.dart';

import '../../core/services/clipboard_service.dart';
import '../../core/theme/app_icons.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_snackbar.dart';
import '../../core/widgets/responsive_center.dart';
import '../../l10n/app_localizations.dart';
import 'widgets/regenerate_button.dart';
import 'widgets/password_generator_panel.dart';

/// Stand-alone password generator tab, for passwords needed outside the vault.
class GeneratorScreen extends StatelessWidget {
  const GeneratorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 64,
        titleSpacing: AppSpacing.screen,
        automaticallyImplyLeading: false,
        title: Text(l10n.passwordGeneratorTitle, style: context.textStyles.headlineSmall),
      ),
      body: ResponsiveCenter(
        maxWidth: AppBreakpoints.formMaxWidth + 80,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.screen, 0, AppSpacing.screen, AppSpacing.huge),
          children: [
            Text(l10n.generatorScreenSubtitle,
                style: context.textStyles.bodyMedium?.copyWith(color: context.palette.textSecondary)),
            const SizedBox(height: AppSpacing.xl),
            PasswordGeneratorPanel(
              onChanged: (_) {},
              actionsBuilder: (context, password, regenerate) => Row(
                children: [
                  RegenerateButton(onPressed: regenerate),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: AppButton(
                      label: l10n.actionCopy,
                      icon: AppIcons.copy,
                      onPressed: () async {
                        await ClipboardService.copy(password, sensitive: true);
                        if (context.mounted) {
                          AppSnackbar.info(context, l10n.feedbackPasswordCopied);
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
