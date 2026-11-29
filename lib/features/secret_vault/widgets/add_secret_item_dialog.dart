import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/services/encryption_service.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_bottom_sheet.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../l10n/app_localizations.dart';
import '../../../model/secret_item_model.dart';
import '../cubits/secret_vault_cubit.dart';

/// Add/edit form for a secret item, shown in a bottom sheet. Pops `true`
/// after saving.
class AddSecretItemDialog extends StatefulWidget {
  final SecretItem? itemToEdit;
  const AddSecretItemDialog({super.key, this.itemToEdit});

  @override
  State<AddSecretItemDialog> createState() => _AddSecretItemDialogState();
}

class _AddSecretItemDialogState extends State<AddSecretItemDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _contentController;
  late final bool _isEditing;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _isEditing = widget.itemToEdit != null;
    _titleController = TextEditingController(text: widget.itemToEdit?.title ?? '');
    // Edit the decrypted content.
    _contentController = TextEditingController(
      text: _isEditing ? EncryptionService().decryptText(widget.itemToEdit!.content) : '',
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final cubit = context.read<SecretVaultCubit>();
    final navigator = Navigator.of(context);
    if (_isEditing) {
      await cubit.updateSecretItem(widget.itemToEdit!.copyWith(
        title: _titleController.text,
        content: _contentController.text,
      ));
    } else {
      await cubit.addSecretItem(title: _titleController.text, content: _contentController.text);
    }
    navigator.pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SheetHandle(),
            SheetHeader(
              title: _isEditing ? l10n.secretVaultEditItemTitle : l10n.secretVaultAddItemTitle,
              trailing: IconButton(
                tooltip: l10n.actionClose,
                icon: const Icon(AppIcons.close),
                onPressed: () => Navigator.of(context).pop(false),
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(AppSpacing.screen, 0, AppSpacing.screen, AppSpacing.lg),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      CustomTextField(
                        controller: _titleController,
                        autofocus: !_isEditing,
                        labelText: l10n.secretVaultTitleHint,
                        prefixIcon: AppIcons.tag,
                        textInputAction: TextInputAction.next,
                        validator: (value) =>
                            (value == null || value.isEmpty) ? l10n.validationTitleEmpty : null,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      CustomTextField(
                        controller: _contentController,
                        labelText: l10n.secretVaultContentHint,
                        prefixIcon: AppIcons.lock,
                        maxLines: 8,
                        minLines: 4,
                        keyboardType: TextInputType.multiline,
                        validator: (value) =>
                            (value == null || value.isEmpty) ? l10n.validationContentEmpty : null,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.screen, 0, AppSpacing.screen, AppSpacing.lg),
              child: AppButton(
                onPressed: _save,
                label: l10n.dialogSave,
                icon: AppIcons.check,
                isLoading: _saving,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
