import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_icons.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/app_dialogs.dart';
import '../../core/widgets/empty_screen.dart';
import '../../core/widgets/responsive_center.dart';
import '../../core/widgets/state_views.dart';
import '../../l10n/app_localizations.dart';
import '../../model/category_model.dart';
import '../home/cubit/account_cubit/cubit.dart';
import '../home/cubit/account_cubit/states.dart';
import '../home/cubit/category_cubit/cubit.dart';
import '../home/cubit/category_cubit/states.dart';
import '../home/widgets/account_form/dialogs/create_category_dialog.dart';
import 'cubit/manage_categories_cubit.dart';

class ManageCategoriesScreen extends StatelessWidget {
  const ManageCategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ManageCategoriesCubit(),
      child: const ManageCategoriesView(),
    );
  }
}

class ManageCategoriesView extends StatelessWidget {
  const ManageCategoriesView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocBuilder<CategoryCubit, CategoryState>(
      builder: (context, categoryState) {
        return BlocBuilder<ManageCategoriesCubit, ManageCategoriesState>(
          builder: (context, manageState) {
            final isSelectionMode = manageState.isSelectionMode;
            final selectedCount = manageState.selectedCategoryIds.length;
            final hasCategories = categoryState is CategoryLoaded && categoryState.categories.isNotEmpty;
            final manageCubit = context.read<ManageCategoriesCubit>();

            return PopScope(
              canPop: !isSelectionMode,
              onPopInvokedWithResult: (didPop, _) {
                if (!didPop && isSelectionMode) manageCubit.toggleSelectionMode();
              },
              child: Scaffold(
                appBar: AppBar(
                  leading: AnimatedSwitcher(
                    duration: AppDurations.medium,
                    transitionBuilder: (child, animation) => ScaleTransition(scale: animation, child: child),
                    child: isSelectionMode
                        ? IconButton(
                            key: const ValueKey('close'),
                            icon: const Icon(AppIcons.close),
                            onPressed: manageCubit.toggleSelectionMode,
                          )
                        : const BackButton(key: ValueKey('back')),
                  ),
                  title: AnimatedSwitcher(
                    duration: AppDurations.medium,
                    child: Text(
                      isSelectionMode ? l10n.manageCategoriesSelected(selectedCount) : l10n.manageCategoriesTitle,
                      key: ValueKey(isSelectionMode),
                    ),
                  ),
                  actions: [
                    AnimatedSwitcher(
                      duration: AppDurations.medium,
                      child: isSelectionMode
                          ? (selectedCount > 0
                              ? IconButton(
                                  key: const ValueKey('delete'),
                                  tooltip: l10n.dialogDelete,
                                  icon: Icon(AppIcons.delete, color: context.palette.danger),
                                  onPressed: () =>
                                      _confirmMultiDelete(context, manageState.selectedCategoryIds),
                                )
                              : TextButton(
                                  key: const ValueKey('select_all'),
                                  onPressed: () {
                                    if (categoryState is CategoryLoaded) {
                                      manageCubit.selectAllCategories(
                                          categoryState.categories.map((c) => c.id!).toList());
                                    }
                                  },
                                  child: Text(l10n.manageCategoriesSelectAll),
                                ))
                          : (hasCategories
                              ? TextButton(
                                  key: const ValueKey('select'),
                                  onPressed: manageCubit.toggleSelectionMode,
                                  child: Text(l10n.manageCategoriesSelect),
                                )
                              : const SizedBox.shrink()),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                  ],
                ),
                body: _buildBody(context, categoryState, manageState),
                floatingActionButton: AnimatedScale(
                  scale: isSelectionMode ? 0 : 1,
                  duration: AppDurations.medium,
                  child: FloatingActionButton.extended(
                    heroTag: 'add-category',
                    onPressed: () => _addCategory(context),
                    icon: const Icon(AppIcons.createFolder),
                    label: Text(l10n.manageCategoriesAddDialogTitle),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, CategoryState categoryState, ManageCategoriesState manageState) {
    final l10n = AppLocalizations.of(context)!;
    final isSelectionMode = manageState.isSelectionMode;

    if (categoryState is CategoryLoading || categoryState is CategoryInitial) {
      return const AppLoadingView();
    }
    if (categoryState is! CategoryLoaded) {
      return AppErrorView(
        message: l10n.errorGeneric,
        onRetry: () => context.read<CategoryCubit>().loadCategories(),
      );
    }
    if (categoryState.categories.isEmpty) {
      return BuildEmptyWidget(
        title: l10n.manageCategoriesEmptyTitle,
        subTitle: l10n.manageCategoriesEmptySubTitle,
        actionLabel: l10n.manageCategoriesAddDialogTitle,
        actionIcon: AppIcons.createFolder,
        onAction: () => _addCategory(context),
      );
    }

    // Account count per category, shown on each row.
    final accountState = context.watch<AccountCubit>().state;
    final counts = <int, int>{};
    if (accountState is AccountLoaded) {
      for (final a in accountState.accounts) {
        counts[a.categoryId] = (counts[a.categoryId] ?? 0) + 1;
      }
    }

    return ResponsiveCenter(
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.screen, 0, AppSpacing.screen, AppSpacing.md),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(AppIcons.info, size: 16, color: context.palette.textTertiary),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(child: Text(l10n.manageCategoriesHint, style: context.textStyles.bodySmall)),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.screen, 0, AppSpacing.screen, 120),
            sliver: SliverReorderableList(
              itemCount: categoryState.categories.length,
              onReorderItem: (oldIndex, newIndex) {
                if (!isSelectionMode) {
                  context.read<CategoryCubit>().reorderCategories(oldIndex, newIndex);
                }
              },
              proxyDecorator: (child, index, animation) => Material(
                color: Colors.transparent,
                elevation: 8,
                shadowColor: Colors.black26,
                borderRadius: AppRadius.lgAll,
                child: child,
              ),
              itemBuilder: (context, index) {
                final category = categoryState.categories[index];
                final isSelected = manageState.selectedCategoryIds.contains(category.id);
                return _CategoryRow(
                  key: ValueKey(category.id),
                  index: index,
                  category: category,
                  accountCount: counts[category.id] ?? 0,
                  isSelectionMode: isSelectionMode,
                  isSelected: isSelected,
                  onTap: () {
                    if (isSelectionMode) {
                      context.read<ManageCategoriesCubit>().selectCategory(category.id!);
                    } else {
                      _editCategory(context, category);
                    }
                  },
                  onLongPress: isSelectionMode
                      ? null
                      : () {
                          final cubit = context.read<ManageCategoriesCubit>();
                          cubit.toggleSelectionMode();
                          cubit.selectCategory(category.id!);
                        },
                  onEdit: () => _editCategory(context, category),
                  onDelete: () => _confirmSingleDelete(context, category),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _addCategory(BuildContext context) async {
    final cubit = context.read<CategoryCubit>();
    final name = await showCategoryNameDialog(context);
    if (name != null && name.isNotEmpty) await cubit.addCategory(name);
  }

  Future<void> _editCategory(BuildContext context, Category category) async {
    final cubit = context.read<CategoryCubit>();
    final name = await showCategoryNameDialog(context, category: category);
    if (name != null && name.isNotEmpty && name != category.name) {
      await cubit.updateCategory(category.copyWith(name: name));
    }
  }

  Future<void> _confirmMultiDelete(BuildContext context, Set<int> categoryIds) async {
    final l10n = AppLocalizations.of(context)!;
    final categoryCubit = context.read<CategoryCubit>();
    final accountCubit = context.read<AccountCubit>();
    final manageCubit = context.read<ManageCategoriesCubit>();

    final confirmed = await showAppConfirmDialog(
      context,
      title: l10n.dialogConfirmDeleteTitle,
      message: l10n.dialogConfirmDeleteMulti(categoryIds.length),
      confirmLabel: l10n.dialogDelete,
      destructive: true,
      icon: AppIcons.delete,
    );
    if (!confirmed) return;

    // Wait for the delete before reloading accounts, so no deleted account
    // is shown again.
    await categoryCubit.deleteMultipleCategories(Set.of(categoryIds));
    await accountCubit.loadAccounts(showLoading: false);
    manageCubit.toggleSelectionMode();
  }

  Future<void> _confirmSingleDelete(BuildContext context, Category category) async {
    final l10n = AppLocalizations.of(context)!;
    final categoryCubit = context.read<CategoryCubit>();
    final accountCubit = context.read<AccountCubit>();

    final confirmed = await showAppConfirmDialog(
      context,
      title: l10n.dialogConfirmDeleteTitle,
      message: l10n.dialogConfirmDeleteCategory,
      confirmLabel: l10n.dialogDelete,
      destructive: true,
      icon: AppIcons.delete,
    );
    if (!confirmed) return;

    await categoryCubit.deleteCategory(category.id!);
    await accountCubit.loadAccounts(showLoading: false);
  }
}

class _CategoryRow extends StatelessWidget {
  final int index;
  final Category category;
  final int accountCount;
  final bool isSelectionMode;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _CategoryRow({
    super.key,
    required this.index,
    required this.category,
    required this.accountCount,
    required this.isSelectionMode,
    required this.isSelected,
    required this.onTap,
    required this.onLongPress,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = context.colors;
    final palette = context.palette;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: AnimatedContainer(
        duration: AppDurations.medium,
        decoration: BoxDecoration(
          color: isSelected ? scheme.primaryContainer.withValues(alpha: 0.5) : scheme.surface,
          borderRadius: AppRadius.lgAll,
          border: Border.all(color: isSelected ? scheme.primary : palette.cardBorder, width: isSelected ? 1.5 : 1),
          boxShadow: palette.cardShadow,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: AppRadius.lgAll,
            onTap: onTap,
            onLongPress: onLongPress,
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(AppSpacing.md, AppSpacing.sm, AppSpacing.xs, AppSpacing.sm),
              child: Row(
                children: [
                  AnimatedSwitcher(
                    duration: AppDurations.fast,
                    child: isSelectionMode
                        ? Checkbox(
                            key: const ValueKey('check'),
                            value: isSelected,
                            onChanged: (_) => onTap(),
                          )
                        : Container(
                            key: const ValueKey('icon'),
                            width: 40,
                            height: 40,
                            margin: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: scheme.primaryContainer,
                              borderRadius: AppRadius.smAll,
                            ),
                            child: Icon(AppIcons.folder, color: scheme.onPrimaryContainer, size: 20),
                          ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(category.name,
                            maxLines: 1, overflow: TextOverflow.ellipsis, style: context.textStyles.titleSmall),
                        const SizedBox(height: 2),
                        Text(l10n.homeScreenAccountCount(accountCount), style: context.textStyles.bodySmall),
                      ],
                    ),
                  ),
                  if (!isSelectionMode) ...[
                    IconButton(
                      tooltip: l10n.manageCategoriesEditDialogTitle,
                      icon: const Icon(AppIcons.edit, size: 20),
                      onPressed: onEdit,
                    ),
                    IconButton(
                      tooltip: l10n.dialogDelete,
                      icon: Icon(AppIcons.delete, color: palette.danger, size: 20),
                      onPressed: onDelete,
                    ),
                    ReorderableDragStartListener(
                      index: index,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.md),
                        child: Icon(AppIcons.drag, color: palette.textTertiary, size: 20),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
