import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';

import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/service_avatar.dart';
import '../../../l10n/app_localizations.dart';
import '../../../model/account_model.dart';
import '../logic/vault_insights.dart';
import 'account_actions.dart';
import 'account_tile.dart';

/// A card for one service inside a category.
///
/// A service with a single account shows that account directly. A service
/// with several accounts has a collapsible header with a reorder action, like
/// the original expansion tiles.
class ServiceGroupCard extends StatefulWidget {
  final String serviceName;
  final int categoryId;
  final List<Account> accounts;
  final VaultInsights? insights;
  final bool initiallyExpanded;

  const ServiceGroupCard({
    super.key,
    required this.serviceName,
    required this.categoryId,
    required this.accounts,
    required this.insights,
    this.initiallyExpanded = false,
  });

  @override
  State<ServiceGroupCard> createState() => _ServiceGroupCardState();
}

class _ServiceGroupCardState extends State<ServiceGroupCard> {
  late bool _expanded = widget.initiallyExpanded;

  @override
  void didUpdateWidget(covariant ServiceGroupCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initiallyExpanded && !oldWidget.initiallyExpanded) {
      _expanded = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final single = widget.accounts.length == 1;

    return AppCard(
      padding: EdgeInsets.zero,
      margin: const EdgeInsets.only(bottom: AppSpacing.sm + 2),
      child: single
          ? _slidable(widget.accounts.first, showService: true)
          : Column(
              children: [
                _GroupHeader(
                  serviceName: widget.serviceName,
                  count: widget.accounts.length,
                  expanded: _expanded,
                  onTap: () => setState(() => _expanded = !_expanded),
                  onReorder: () => AccountActions.openReorder(
                    context,
                    categoryId: widget.categoryId,
                    serviceName: widget.serviceName,
                  ),
                ),
                AnimatedCrossFade(
                  duration: AppDurations.medium,
                  sizeCurve: AppDurations.curve,
                  crossFadeState:
                      _expanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
                  firstChild: const SizedBox(width: double.infinity),
                  secondChild: Column(
                    children: [
                      for (final account in widget.accounts) ...[
                        const Divider(indent: AppSpacing.lg, endIndent: AppSpacing.lg),
                        _slidable(account, showService: false),
                      ],
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Widget _slidable(Account account, {required bool showService}) {
    final l10n = AppLocalizations.of(context)!;
    final palette = context.palette;
    final insights = widget.insights;

    return Slidable(
      key: ValueKey(account.id),
      groupTag: 'accounts',
      startActionPane: ActionPane(
        motion: const BehindMotion(),
        extentRatio: 0.26,
        children: [
          SlidableAction(
            onPressed: (_) => AccountActions.openForm(context, account: account),
            backgroundColor: context.colors.primary,
            foregroundColor: context.colors.onPrimary,
            icon: AppIcons.edit,
            label: l10n.accountCardEdit,
          ),
        ],
      ),
      endActionPane: ActionPane(
        motion: const BehindMotion(),
        extentRatio: 0.26,
        children: [
          SlidableAction(
            onPressed: (_) => AccountActions.confirmDelete(context, account),
            backgroundColor: palette.danger,
            foregroundColor: Colors.white,
            icon: AppIcons.delete,
            label: l10n.accountCardDelete,
          ),
        ],
      ),
      child: AccountTile(
        account: account,
        showService: showService,
        isWeak: insights?.weakIds.contains(account.id) ?? false,
        isReused: insights?.reusedIds.contains(account.id) ?? false,
      ),
    );
  }
}

class _GroupHeader extends StatelessWidget {
  final String serviceName;
  final int count;
  final bool expanded;
  final VoidCallback onTap;
  final VoidCallback onReorder;

  const _GroupHeader({
    required this.serviceName,
    required this.count,
    required this.expanded,
    required this.onTap,
    required this.onReorder,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
            AppSpacing.lg, AppSpacing.md, AppSpacing.xs, AppSpacing.md),
        child: Row(
          children: [
            ServiceAvatar(name: serviceName, size: 44),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(serviceName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textStyles.titleSmall),
                  const SizedBox(height: 2),
                  Text(l10n.homeScreenAccountCount(count), style: context.textStyles.bodySmall),
                ],
              ),
            ),
            IconButton(
              tooltip: l10n.reorderToolTip,
              visualDensity: VisualDensity.compact,
              icon: const Icon(AppIcons.reorder, size: 20),
              onPressed: onReorder,
            ),
            AnimatedRotation(
              turns: expanded ? 0.5 : 0,
              duration: AppDurations.medium,
              curve: AppDurations.curve,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: Icon(AppIcons.chevronDown, size: 20, color: context.palette.textSecondary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
