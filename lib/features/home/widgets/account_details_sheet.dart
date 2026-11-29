import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/utils/password_strength.dart';
import '../../../core/widgets/app_bottom_sheet.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/copy_icon_button.dart';
import '../../../core/widgets/service_avatar.dart';
import '../../../l10n/app_localizations.dart';
import '../../../model/account_model.dart';
import '../cubit/category_cubit/cubit.dart';
import '../cubit/category_cubit/states.dart';
import 'account_actions.dart';
import 'account_form/widgets/password_strength.dart';

/// Read-only view of one account. Every field can be copied, the password
/// can be revealed, and edit/delete are one tap away.
class AccountDetailsSheet extends StatefulWidget {
  final Account account;
  const AccountDetailsSheet({super.key, required this.account});

  @override
  State<AccountDetailsSheet> createState() => _AccountDetailsSheetState();
}

class _AccountDetailsSheetState extends State<AccountDetailsSheet> {
  String? _revealed;

  Future<void> _toggleReveal() async {
    if (_revealed != null) {
      setState(() => _revealed = null);
      return;
    }
    final plain = await AccountActions.revealPassword(context, widget.account);
    if (plain != null && mounted) setState(() => _revealed = plain);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final account = widget.account;
    final categoryState = context.watch<CategoryCubit>().state;
    final categoryName = categoryState is CategoryLoaded
        ? categoryState.categories.where((c) => c.id == account.categoryId).firstOrNull?.name
        : null;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return Column(
          children: [
            const SheetHandle(),
            Expanded(
              child: ListView(
                controller: scrollController,
                padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screen, AppSpacing.sm, AppSpacing.screen, AppSpacing.xl),
                children: [
                  Row(
                    children: [
                      ServiceAvatar(name: account.serviceName, size: 56),
                      const SizedBox(width: AppSpacing.lg),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(account.serviceName,
                                style: context.textStyles.headlineSmall,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis),
                            if (categoryName != null) ...[
                              const SizedBox(height: 4),
                              _Pill(icon: AppIcons.folder, label: categoryName),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  _FieldGroup(children: [
                    _DetailField(
                      icon: AppIcons.user,
                      label: l10n.accountDetailsUsernameOrEmail,
                      value: account.username,
                      onCopy: () => AccountActions.copyText(
                          context, l10n.accountDetailsUsernameOrEmail, account.username),
                    ),
                    _DetailField(
                      icon: AppIcons.lock,
                      label: l10n.accountDetailsPassword,
                      value: _revealed ?? '••••••••••••',
                      mono: true,
                      muted: _revealed == null,
                      extra: _revealed == null
                          ? null
                          : Padding(
                              padding: const EdgeInsets.only(top: AppSpacing.sm),
                              child: PasswordStrengthIndicator(
                                strength: PasswordStrength.score(_revealed!),
                              ),
                            ),
                      trailing: IconButton(
                        tooltip: _revealed != null
                            ? l10n.actionHidePassword
                            : l10n.actionShowPassword,
                        visualDensity: VisualDensity.compact,
                        icon: Icon(_revealed != null ? AppIcons.eyeSlash : AppIcons.eye, size: 20),
                        onPressed: _toggleReveal,
                      ),
                      onCopy: () => AccountActions.copyPassword(context, account),
                    ),
                    if (account.recoveryAccount?.isNotEmpty ?? false)
                      _DetailField(
                        icon: AppIcons.email,
                        label: l10n.accountDetailsRecoveryEmail,
                        value: account.recoveryAccount!,
                        onCopy: () => AccountActions.copyText(
                            context, l10n.accountDetailsRecoveryEmail, account.recoveryAccount!),
                      ),
                    if (account.phoneNumbers?.isNotEmpty ?? false)
                      _DetailField(
                        icon: AppIcons.phone,
                        label: l10n.accountDetailsPhone,
                        value: account.phoneNumbers!,
                        onCopy: () => AccountActions.copyText(
                            context, l10n.accountDetailsPhone, account.phoneNumbers!),
                      ),
                  ]),
                  if (account.customFields.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.lg),
                    _FieldGroup(children: [
                      for (final entry in account.customFields.entries)
                        _DetailField(
                          icon: AppIcons.customField,
                          label: entry.key,
                          value: entry.value,
                          onCopy: () => AccountActions.copyText(context, entry.key, entry.value),
                        ),
                    ]),
                  ],
                  if (account.notes?.isNotEmpty ?? false) ...[
                    const SizedBox(height: AppSpacing.lg),
                    _FieldGroup(children: [
                      _DetailField(
                        icon: AppIcons.note,
                        label: l10n.notes,
                        value: account.notes!,
                        multiline: true,
                        onCopy: () => AccountActions.copyText(context, l10n.notes, account.notes!),
                      ),
                    ]),
                  ],
                ],
              ),
            ),
            SafeArea(
              top: false,
              child: Container(
                padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screen, AppSpacing.md, AppSpacing.screen, AppSpacing.md),
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: context.colors.outlineVariant)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: AppButton.outline(
                        label: l10n.accountCardDelete,
                        icon: AppIcons.delete,
                        color: context.palette.danger,
                        onPressed: () async {
                          final deleted = await AccountActions.confirmDelete(context, account);
                          if (deleted && context.mounted) Navigator.of(context).pop();
                        },
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: AppButton(
                        label: l10n.accountCardEdit,
                        icon: AppIcons.edit,
                        onPressed: () async {
                          final navigator = Navigator.of(context);
                          final saved = await AccountActions.openForm(context, account: account);
                          if (saved) navigator.pop();
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _FieldGroup extends StatelessWidget {
  final List<Widget> children;
  const _FieldGroup({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.colors.surfaceContainerLow,
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: context.palette.cardBorder),
      ),
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const Divider(indent: 52),
            children[i],
          ],
        ],
      ),
    );
  }
}

class _DetailField extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Future<bool> Function() onCopy;
  final Widget? trailing;
  final Widget? extra;
  final bool mono;
  final bool muted;
  final bool multiline;

  const _DetailField({
    required this.icon,
    required this.label,
    required this.value,
    required this.onCopy,
    this.trailing,
    this.extra,
    this.mono = false,
    this.muted = false,
    this.multiline = false,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final valueStyle = mono
        ? AppTextStyles.mono.copyWith(
            fontSize: 15,
            color: muted ? palette.textTertiary : palette.textPrimary,
            letterSpacing: muted ? 2 : 0.4,
          )
        : context.textStyles.bodyLarge?.copyWith(fontWeight: FontWeight.w500);

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(AppSpacing.lg, AppSpacing.md, AppSpacing.xs, AppSpacing.md),
      child: Row(
        crossAxisAlignment: multiline ? CrossAxisAlignment.start : CrossAxisAlignment.center,
        children: [
          Icon(icon, size: 20, color: context.colors.primary),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: context.textStyles.labelMedium),
                const SizedBox(height: 3),
                SelectableText(value, style: valueStyle, minLines: 1, maxLines: multiline ? null : 3),
                ?extra,
              ],
            ),
          ),
          ?trailing,
          CopyIconButton(onCopy: onCopy),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  final IconData icon;
  final String label;
  const _Pill({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: context.colors.primaryContainer.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: context.colors.onPrimaryContainer),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: context.textStyles.labelMedium?.copyWith(color: context.colors.onPrimaryContainer),
            ),
          ),
        ],
      ),
    );
  }
}
