import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/theme/app_palette.dart';
import '../../../../../core/theme/app_tokens.dart';
import '../../../../../core/widgets/app_button.dart';
import '../../../../../core/widgets/custom_text_field.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../../model/category_model.dart';
import '../../../cubit/category_cubit/cubit.dart';

/// Asks for a category name and creates the category. Resolves to the new
/// category id, or `null` when cancelled.
Future<int?> showCreateCategoryDialog(BuildContext context) async {
  final categoryCubit = context.read<CategoryCubit>();
  final name = await showCategoryNameDialog(context);
  if (name == null || name.isEmpty) return null;
  return categoryCubit.addCategory(name);
}

/// Dialog for creating or renaming a category. Resolves to the trimmed name.
Future<String?> showCategoryNameDialog(BuildContext context, {Category? category}) {
  return showDialog<String>(
    context: context,
    builder: (_) => _CategoryNameDialog(category: category),
  );
}

class _CategoryNameDialog extends StatefulWidget {
  final Category? category;
  const _CategoryNameDialog({this.category});

  @override
  State<_CategoryNameDialog> createState() => _CategoryNameDialogState();
}

class _CategoryNameDialogState extends State<_CategoryNameDialog> {
  late final _controller = TextEditingController(text: widget.category?.name ?? '');
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      Navigator.of(context).pop(_controller.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isEditing = widget.category != null;

    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: context.colors.primaryContainer,
                        borderRadius: AppRadius.mdAll,
                      ),
                      child: Icon(isEditing ? AppIcons.edit : AppIcons.createFolder,
                          color: context.colors.onPrimaryContainer, size: 22),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Text(
                        isEditing ? l10n.manageCategoriesEditDialogTitle : l10n.manageCategoriesAddDialogTitle,
                        style: context.textStyles.titleLarge,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),
                CustomTextField(
                  controller: _controller,
                  autofocus: true,
                  labelText: l10n.manageCategoriesNameHint,
                  prefixIcon: AppIcons.folder,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _submit(),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? l10n.validationCategoryNameEmpty : null,
                ),
                const SizedBox(height: AppSpacing.xxl),
                Row(
                  children: [
                    Expanded(
                      child: AppButton.outline(
                        label: l10n.dialogCancel,
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: AppButton(
                        label: isEditing ? l10n.dialogSave : l10n.dialogCreate,
                        onPressed: _submit,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
