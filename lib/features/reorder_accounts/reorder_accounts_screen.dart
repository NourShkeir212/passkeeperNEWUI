import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:secure_accounts/l10n/app_localizations.dart';

import '../../core/theme/app_icons.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/responsive_center.dart';
import '../../core/widgets/service_avatar.dart';
import '../../model/account_model.dart';
import '../home/cubit/account_cubit/cubit.dart';
import '../home/cubit/account_cubit/states.dart';

/// Drag-and-drop reordering of the accounts inside one service group.
class ReorderAccountsScreen extends StatefulWidget {
  final int categoryId;
  final String serviceName;

  const ReorderAccountsScreen({
    super.key,
    required this.categoryId,
    required this.serviceName,
  });

  @override
  State<ReorderAccountsScreen> createState() => _ReorderAccountsScreenState();
}

class _ReorderAccountsScreenState extends State<ReorderAccountsScreen> {
  late List<Account> _accountsForService;

  @override
  void initState() {
    super.initState();
    final accountState = context.read<AccountCubit>().state;
    _accountsForService = accountState is AccountLoaded
        ? accountState.accounts
            .where((a) => a.categoryId == widget.categoryId && a.serviceName == widget.serviceName)
            .toList()
        : [];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = context.palette;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            ServiceAvatar(name: widget.serviceName, size: 32),
            const SizedBox(width: AppSpacing.md),
            Flexible(
              child: Text('${l10n.reorderScreenTitle} ${widget.serviceName}', overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
      ),
      body: ResponsiveCenter(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.sm, AppSpacing.screen, AppSpacing.lg),
                child: Row(
                  children: [
                    Icon(AppIcons.info, size: 16, color: palette.textTertiary),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(child: Text(l10n.reorderScreenHint, style: context.textStyles.bodySmall)),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
              sliver: SliverReorderableList(
                itemCount: _accountsForService.length,
                proxyDecorator: (child, index, animation) => Material(
                  color: Colors.transparent,
                  elevation: 8,
                  shadowColor: Colors.black26,
                  borderRadius: AppRadius.lgAll,
                  child: child,
                ),
                itemBuilder: (context, index) {
                  final account = _accountsForService[index];
                  return ReorderableDelayedDragStartListener(
                    key: ValueKey(account.id),
                    index: index,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: Container(
                        decoration: BoxDecoration(
                          color: context.colors.surface,
                          borderRadius: AppRadius.lgAll,
                          border: Border.all(color: palette.cardBorder),
                          boxShadow: palette.cardShadow,
                        ),
                        padding: const EdgeInsetsDirectional.fromSTEB(
                            AppSpacing.lg, AppSpacing.md, AppSpacing.xs, AppSpacing.md),
                        child: Row(
                          children: [
                            Container(
                              width: 28,
                              height: 28,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: context.colors.primaryContainer,
                                shape: BoxShape.circle,
                              ),
                              child: Text(
                                '${index + 1}',
                                style: context.textStyles.labelMedium
                                    ?.copyWith(color: context.colors.onPrimaryContainer),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Text(
                                account.username,
                                style: context.textStyles.titleSmall,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            ReorderableDragStartListener(
                              index: index,
                              child: Padding(
                                padding: const EdgeInsets.all(AppSpacing.md),
                                child: Icon(AppIcons.drag, color: palette.textTertiary, size: 20),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
                onReorderItem: (oldIndex, newIndex) {
                  // newIndex is already adjusted for the removed item.
                  setState(() {
                    final item = _accountsForService.removeAt(oldIndex);
                    _accountsForService.insert(newIndex, item);
                  });
                  context.read<AccountCubit>().persistAccountReorder(_accountsForService);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
