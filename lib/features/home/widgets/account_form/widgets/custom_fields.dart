import 'package:flutter/material.dart';

import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/theme/app_palette.dart';
import '../../../../../core/theme/app_tokens.dart';
import '../../../../../core/widgets/custom_text_field.dart';
import '../../../../../l10n/app_localizations.dart';

/// Editable list of up to [maxCustomFields] key/value pairs.
class CustomFieldsSection extends StatelessWidget {
  final List<Map<String, TextEditingController>> customFields;
  final int maxCustomFields;
  final VoidCallback onChanged;

  const CustomFieldsSection({
    super.key,
    required this.customFields,
    required this.maxCustomFields,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = context.palette;
    final canAdd = customFields.length < maxCustomFields;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < customFields.length; i++)
          Container(
            key: ObjectKey(customFields[i]),
            margin: const EdgeInsets.only(bottom: AppSpacing.md),
            padding: const EdgeInsetsDirectional.fromSTEB(AppSpacing.md, AppSpacing.md, AppSpacing.xs, AppSpacing.md),
            decoration: BoxDecoration(
              color: context.colors.surfaceContainerLow,
              borderRadius: AppRadius.lgAll,
              border: Border.all(color: palette.cardBorder),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    children: [
                      CustomTextField(
                        controller: customFields[i]['key']!,
                        labelText: l10n.customFieldsFieldName,
                        prefixIcon: AppIcons.tag,
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      CustomTextField(
                        controller: customFields[i]['value']!,
                        labelText: l10n.customFieldsValue,
                        prefixIcon: AppIcons.keyboard,
                        textInputAction: TextInputAction.next,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: MaterialLocalizations.of(context).deleteButtonTooltip,
                  icon: Icon(AppIcons.delete, color: palette.danger, size: 20),
                  onPressed: () {
                    final removed = customFields.removeAt(i);
                    onChanged();
                    // Dispose after the frame, when the fields are gone.
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      removed['key']!.dispose();
                      removed['value']!.dispose();
                    });
                  },
                ),
              ],
            ),
          ),
        if (canAdd)
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
              side: BorderSide(color: context.colors.outline, style: BorderStyle.solid),
            ),
            icon: const Icon(AppIcons.add, size: 20),
            label: Text(l10n.customFieldsAddButton),
            onPressed: () {
              customFields.add({'key': TextEditingController(), 'value': TextEditingController()});
              onChanged();
            },
          ),
      ],
    );
  }
}
