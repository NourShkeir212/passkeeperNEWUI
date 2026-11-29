import 'package:flutter/material.dart';

import '../../../core/services/clipboard_service.dart';
import '../../../core/services/encryption_service.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/copy_icon_button.dart';
import '../../../core/widgets/service_avatar.dart';
import '../../../l10n/app_localizations.dart';
import '../../../model/secret_item_model.dart';

enum _ItemMenu { edit, delete }

class SecretItemCard extends StatefulWidget {
  final SecretItem item;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const SecretItemCard({
    super.key,
    required this.item,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  State<SecretItemCard> createState() => _SecretItemCardState();
}

class _SecretItemCardState extends State<SecretItemCard> {
  bool _isContentVisible = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = context.palette;

    return AppCard(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsetsDirectional.fromSTEB(AppSpacing.lg, AppSpacing.md, AppSpacing.xs, AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconBadge(icon: AppIcons.lockBold, color: context.colors.secondary, size: 36),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  widget.item.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textStyles.titleMedium,
                ),
              ),
              IconButton(
                tooltip: _isContentVisible ? l10n.actionHidePassword : l10n.actionShowPassword,
                visualDensity: VisualDensity.compact,
                icon: Icon(_isContentVisible ? AppIcons.eyeSlash : AppIcons.eye, size: 20),
                onPressed: () => setState(() => _isContentVisible = !_isContentVisible),
              ),
              CopyIconButton(
                onCopy: () async {
                  final plain = EncryptionService().tryDecryptText(widget.item.content);
                  if (plain == null) return false;
                  await ClipboardService.copy(plain, sensitive: true);
                  if (context.mounted) AppSnackbar.info(context, l10n.feedbackSecretItemContentCopied);
                  return true;
                },
              ),
              PopupMenuButton<_ItemMenu>(
                icon: const Icon(AppIcons.more, size: 20),
                onSelected: (v) => v == _ItemMenu.edit ? widget.onEdit() : widget.onDelete(),
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: _ItemMenu.edit,
                    child: Row(children: [
                      Icon(AppIcons.edit, size: 20, color: palette.textSecondary),
                      const SizedBox(width: AppSpacing.md),
                      Text(l10n.accountCardEdit),
                    ]),
                  ),
                  PopupMenuItem(
                    value: _ItemMenu.delete,
                    child: Row(children: [
                      Icon(AppIcons.delete, size: 20, color: palette.danger),
                      const SizedBox(width: AppSpacing.md),
                      Text(l10n.accountCardDelete, style: TextStyle(color: palette.danger)),
                    ]),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Padding(
            padding: const EdgeInsetsDirectional.only(end: AppSpacing.md),
            child: AnimatedSize(
              duration: AppDurations.medium,
              curve: AppDurations.curve,
              alignment: AlignmentDirectional.topStart,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: context.colors.surfaceContainerLow,
                  borderRadius: AppRadius.mdAll,
                  border: Border.all(color: palette.cardBorder),
                ),
                child: _isContentVisible
                    ? SelectableText(
                        // Decrypt only while it is shown.
                        EncryptionService().decryptText(widget.item.content),
                        style: AppTextStyles.mono.copyWith(fontSize: 14, color: palette.textPrimary, height: 1.5),
                      )
                    : Text(
                        '•••• •••• •••• ••••',
                        style: AppTextStyles.mono.copyWith(color: palette.textTertiary, letterSpacing: 2),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
