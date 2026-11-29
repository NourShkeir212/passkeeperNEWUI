import 'package:flutter/material.dart';

import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../l10n/app_localizations.dart';

/// Square tonal icon button that creates a new password.
class RegenerateButton extends StatelessWidget {
  final VoidCallback onPressed;
  const RegenerateButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    return Tooltip(
      message: AppLocalizations.of(context)!.generatorRegenerate,
      child: Material(
        color: scheme.primary.withValues(alpha: context.isDark ? 0.16 : 0.10),
        borderRadius: AppRadius.mdAll,
        child: InkWell(
          borderRadius: AppRadius.mdAll,
          onTap: onPressed,
          child: SizedBox(
            width: 56,
            height: 52,
            child: Icon(AppIcons.refresh, color: scheme.primary),
          ),
        ),
      ),
    );
  }
}
