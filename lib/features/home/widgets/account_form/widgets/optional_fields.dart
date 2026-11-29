import 'package:flutter/material.dart';

import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/theme/app_tokens.dart';
import '../../../../../core/widgets/custom_text_field.dart';
import '../../../../../l10n/app_localizations.dart';

/// Recovery e-mail and phone fields. Notes live in their own field.
class OptionalFields extends StatelessWidget {
  final TextEditingController recoveryController;
  final TextEditingController phoneController;

  const OptionalFields({
    super.key,
    required this.recoveryController,
    required this.phoneController,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      children: [
        _ClearableField(
          controller: recoveryController,
          label: l10n.accountFormRecoveryHint,
          icon: AppIcons.email,
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: AppSpacing.md),
        _ClearableField(
          controller: phoneController,
          label: l10n.accountFormPhoneHint,
          icon: AppIcons.phone,
          keyboardType: TextInputType.phone,
        ),
      ],
    );
  }
}

class NotesField extends StatelessWidget {
  final TextEditingController controller;
  const NotesField({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return _ClearableField(
      controller: controller,
      label: AppLocalizations.of(context)!.notes,
      icon: AppIcons.note,
      keyboardType: TextInputType.multiline,
      multiline: true,
    );
  }
}

/// A text field with a clear button that shows only while it has text.
class _ClearableField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final TextInputType keyboardType;
  final bool multiline;

  const _ClearableField({
    required this.controller,
    required this.label,
    required this.icon,
    required this.keyboardType,
    this.multiline = false,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) => CustomTextField(
        controller: controller,
        labelText: label,
        prefixIcon: icon,
        keyboardType: keyboardType,
        maxLines: multiline ? null : 1,
        minLines: multiline ? 3 : null,
        textInputAction: multiline ? TextInputAction.newline : TextInputAction.next,
        suffixIcon: value.text.isEmpty
            ? null
            : IconButton(
                tooltip: MaterialLocalizations.of(context).deleteButtonTooltip,
                onPressed: controller.clear,
                icon: const Icon(AppIcons.close, size: 18),
              ),
      ),
    );
  }
}
