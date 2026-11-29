import 'package:flutter/material.dart';
import 'package:secure_accounts/l10n/app_localizations.dart';

import '../theme/app_icons.dart';
import '../theme/app_palette.dart';
import '../theme/app_tokens.dart';
import 'app_button.dart';

/// Asks for the master password. Resolves to the entered password, or `null`
/// when the user cancels.
Future<String?> showMasterPasswordDialog(BuildContext context, {String? title, String? content}) {
  return showDialog<String>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _MasterPasswordDialog(title: title, content: content),
  );
}

class _MasterPasswordDialog extends StatefulWidget {
  final String? title;
  final String? content;
  const _MasterPasswordDialog({this.title, this.content});

  @override
  State<_MasterPasswordDialog> createState() => _MasterPasswordDialogState();
}

class _MasterPasswordDialogState extends State<_MasterPasswordDialog> {
  final _controller = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _visible = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      Navigator.of(context).pop(_controller.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = context.colors;

    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(AppIcons.lock, color: scheme.onPrimaryContainer, size: 26),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  widget.title ?? l10n.dialogUnlockVaultTitle,
                  textAlign: TextAlign.center,
                  style: context.textStyles.titleLarge,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  widget.content ?? l10n.dialogUnlockToContinue,
                  textAlign: TextAlign.center,
                  style: context.textStyles.bodyMedium?.copyWith(color: context.palette.textSecondary),
                ),
                const SizedBox(height: AppSpacing.xl),
                TextFormField(
                  controller: _controller,
                  obscureText: !_visible,
                  autofocus: true,
                  enableSuggestions: false,
                  autocorrect: false,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _submit(),
                  decoration: InputDecoration(
                    labelText: l10n.accountFormPasswordHint,
                    prefixIcon: const Icon(AppIcons.password, size: 20),
                    suffixIcon: IconButton(
                      icon: Icon(_visible ? AppIcons.eyeSlash : AppIcons.eye, size: 20),
                      onPressed: () => setState(() => _visible = !_visible),
                    ),
                  ),
                  validator: (v) => (v == null || v.isEmpty) ? l10n.validationPasswordEmpty : null,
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
                        label: l10n.dialogUnlock,
                        icon: AppIcons.unlock,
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
