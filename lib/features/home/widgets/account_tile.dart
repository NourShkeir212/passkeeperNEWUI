import 'package:flutter/material.dart';

import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/copy_icon_button.dart';
import '../../../core/widgets/service_avatar.dart';
import '../../../l10n/app_localizations.dart';
import '../../../model/account_model.dart';
import 'account_actions.dart';

/// One account row: identity, masked password, quick actions (reveal, copy)
/// and an overflow menu.
class AccountTile extends StatefulWidget {
  final Account account;

  /// Shows the service avatar and name. Used when the service group holds a
  /// single account and the tile stands alone.
  final bool showService;

  /// Health badges for the password.
  final bool isWeak;
  final bool isReused;

  const AccountTile({
    super.key,
    required this.account,
    this.showService = false,
    this.isWeak = false,
    this.isReused = false,
  });

  @override
  State<AccountTile> createState() => _AccountTileState();
}

enum _MenuAction { details, copyUsername, edit, delete }

class _AccountTileState extends State<AccountTile> {
  String? _revealed;

  @override
  void didUpdateWidget(covariant AccountTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Hide the old plain text when the account's password changed.
    if (oldWidget.account.password != widget.account.password) _revealed = null;
  }

  Future<void> _toggleReveal() async {
    if (_revealed != null) {
      setState(() => _revealed = null);
      return;
    }
    final plain = await AccountActions.revealPassword(context, widget.account);
    if (plain != null && mounted) setState(() => _revealed = plain);
  }

  Future<void> _onMenu(_MenuAction action) async {
    final l10n = AppLocalizations.of(context)!;
    switch (action) {
      case _MenuAction.details:
        await AccountActions.openDetails(context, widget.account);
      case _MenuAction.copyUsername:
        await AccountActions.copyText(
            context, l10n.accountDetailsUsernameOrEmail, widget.account.username);
      case _MenuAction.edit:
        await AccountActions.openForm(context, account: widget.account);
      case _MenuAction.delete:
        await AccountActions.confirmDelete(context, widget.account);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = context.palette;
    final account = widget.account;

    final leading = widget.showService
        ? ServiceAvatar(name: account.serviceName, size: 44)
        : Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: context.colors.surfaceContainer,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Icon(AppIcons.user, size: 18, color: palette.textSecondary),
          );

    final passwordText = Text(
      _revealed ?? '••••••••••',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: AppTextStyles.mono.copyWith(
        fontSize: 13.5,
        color: _revealed != null ? palette.textPrimary : palette.textTertiary,
        letterSpacing: _revealed != null ? 0.4 : 2,
      ),
    );

    return InkWell(
      onTap: () => AccountActions.openDetails(context, account),
      onLongPress: () => AccountActions.copyPassword(context, account),
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          widget.showService ? AppSpacing.lg : AppSpacing.lg,
          AppSpacing.md,
          AppSpacing.xs,
          AppSpacing.md,
        ),
        child: Row(
          children: [
            leading,
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          widget.showService ? account.serviceName : account.username,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.textStyles.titleSmall,
                        ),
                      ),
                      if (widget.isWeak) ...[
                        const SizedBox(width: 6),
                        _HealthDot(color: palette.danger, tooltip: l10n.insightsWeak),
                      ],
                      if (widget.isReused) ...[
                        const SizedBox(width: 4),
                        _HealthDot(color: palette.warning, tooltip: l10n.insightsReused),
                      ],
                    ],
                  ),
                  if (widget.showService) ...[
                    const SizedBox(height: 1),
                    Text(
                      account.username,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textStyles.bodySmall,
                    ),
                  ],
                  const SizedBox(height: 2),
                  AnimatedSwitcher(
                    duration: AppDurations.fast,
                    layoutBuilder: (current, previous) => Stack(
                      alignment: AlignmentDirectional.centerStart,
                      children: [...previous, ?current],
                    ),
                    child: KeyedSubtree(key: ValueKey(_revealed != null), child: passwordText),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: _revealed != null ? l10n.actionHidePassword : l10n.actionShowPassword,
              visualDensity: VisualDensity.compact,
              onPressed: _toggleReveal,
              icon: Icon(_revealed != null ? AppIcons.eyeSlash : AppIcons.eye, size: 20),
            ),
            CopyIconButton(
              tooltip: l10n.actionCopyPassword,
              onCopy: () => AccountActions.copyPassword(context, account),
            ),
            PopupMenuButton<_MenuAction>(
              tooltip: MaterialLocalizations.of(context).showMenuTooltip,
              icon: const Icon(AppIcons.more, size: 20),
              onSelected: _onMenu,
              itemBuilder: (context) => [
                _menuItem(_MenuAction.details, AppIcons.info, l10n.actionViewDetails),
                _menuItem(_MenuAction.copyUsername, AppIcons.user, l10n.actionCopyUsername),
                _menuItem(_MenuAction.edit, AppIcons.edit, l10n.accountCardEdit),
                const PopupMenuDivider(),
                _menuItem(_MenuAction.delete, AppIcons.delete, l10n.accountCardDelete,
                    color: palette.danger),
              ],
            ),
          ],
        ),
      ),
    );
  }

  PopupMenuItem<_MenuAction> _menuItem(_MenuAction value, IconData icon, String label,
      {Color? color}) {
    return PopupMenuItem<_MenuAction>(
      value: value,
      child: Row(
        children: [
          Icon(icon, size: 20, color: color ?? context.palette.textSecondary),
          const SizedBox(width: AppSpacing.md),
          Text(label, style: color != null ? TextStyle(color: color) : null),
        ],
      ),
    );
  }
}

class _HealthDot extends StatelessWidget {
  final Color color;
  final String tooltip;
  const _HealthDot({required this.color, required this.tooltip});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
    );
  }
}
