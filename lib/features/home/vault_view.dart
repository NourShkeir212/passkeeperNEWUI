import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_icons.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/widgets/app_search_field.dart';
import '../../core/widgets/app_title_name.dart';
import '../../core/widgets/empty_screen.dart';
import '../../core/widgets/responsive_center.dart';
import '../../core/widgets/state_views.dart';
import '../../l10n/app_localizations.dart';
import '../../model/category_model.dart';
import '../auth/cubit/auth_cubit/cubit.dart';
import '../auth/vault_unlock.dart';
import '../secret_vault/cubits/secret_vault_cubit.dart';
import '../secret_vault/screens/secret_vault_wrapper.dart';
import 'cubit/account_cubit/cubit.dart';
import 'cubit/account_cubit/states.dart';
import 'cubit/category_cubit/cubit.dart';
import 'cubit/category_cubit/states.dart';
import 'widgets/account_actions.dart';
import 'widgets/account_list.dart';
import 'widgets/category_filter_chips.dart';
import 'widgets/vault_insights_card.dart';

/// The vault tab: header, search, health dashboard, category chips and the
/// grouped account list.
class VaultView extends StatefulWidget {
  const VaultView({super.key});

  @override
  State<VaultView> createState() => _VaultViewState();
}

class _VaultViewState extends State<VaultView> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  bool _fabExtended = true;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    final direction = _scrollController.position.userScrollDirection;
    final extended = direction != ScrollDirection.reverse || _scrollController.offset < 40;
    if (extended != _fabExtended) setState(() => _fabExtended = extended);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _openSecretVault() async {
    // Secret items are encrypted with the master key, so the vault key must
    // be in memory first.
    final unlocked = await ensureVaultUnlocked(context);
    if (!unlocked || !mounted) return;
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => BlocProvider(
        create: (_) => SecretVaultCubit(),
        child: const SecretVaultWrapper(),
      ),
    ));
  }

  Future<void> _unlockForInsights() async {
    final ok = await ensureVaultUnlocked(context);
    if (ok && mounted) context.read<AccountCubit>().refreshInsights();
  }

  Future<void> _refresh() async {
    await Future.wait([
      context.read<AccountCubit>().loadAccounts(showLoading: false),
      context.read<CategoryCubit>().loadCategories(showLoading: false),
    ]);
  }

  /// Swipe left/right to step through the category chips. This keeps the
  /// original gesture, mirrored in right-to-left layouts.
  void _onHorizontalSwipe(DragEndDetails details, List<Category> categories, int? selectedId) {
    final velocity = details.primaryVelocity ?? 0;
    if (velocity.abs() < 300 || categories.length < 2) return;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final forward = isRtl ? velocity > 0 : velocity < 0;

    // Index 0 is "All", then one index per category.
    final current = selectedId == null ? 0 : categories.indexWhere((c) => c.id == selectedId) + 1;
    final next = (current + (forward ? 1 : -1)).clamp(0, categories.length);
    if (next == current) return;
    context.read<AccountCubit>().filterByCategory(next == 0 ? null : categories[next - 1].id);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add-account',
        onPressed: () => AccountActions.openForm(context),
        isExtended: _fabExtended,
        icon: const Icon(AppIcons.add),
        label: Text(l10n.homeAddAccount),
      ),
      body: BlocBuilder<CategoryCubit, CategoryState>(
        builder: (context, categoryState) {
          return BlocBuilder<AccountCubit, AccountState>(
            builder: (context, accountState) {
              return _buildBody(context, accountState, categoryState);
            },
          );
        },
      ),
    );
  }

  Widget _buildBody(BuildContext context, AccountState accountState, CategoryState categoryState) {
    final l10n = AppLocalizations.of(context)!;

    final header = SliverAppBar(
      floating: true,
      snap: true,
      automaticallyImplyLeading: false,
      toolbarHeight: 64,
      titleSpacing: AppSpacing.screen,
      title: GestureDetector(
        // Hidden gesture: long-press the wordmark to open the Secret Vault.
        onLongPress: _openSecretVault,
        behavior: HitTestBehavior.opaque,
        child: const AppTitleNameWidget(fontSize: 26),
      ),
      actions: [
        IconButton(
          tooltip: l10n.homeLockNow,
          icon: const Icon(AppIcons.lock),
          onPressed: () => context.read<AuthCubit>().lock(),
        ),
        const SizedBox(width: AppSpacing.sm),
      ],
    );

    if (accountState is AccountFailure || categoryState is CategoryFailure) {
      return CustomScrollView(slivers: [
        header,
        SliverFillRemaining(
          hasScrollBody: false,
          child: AppErrorView(message: l10n.errorGeneric, onRetry: _refresh),
        ),
      ]);
    }

    if (accountState is! AccountLoaded || categoryState is! CategoryLoaded) {
      return CustomScrollView(slivers: [
        header,
        const SliverFillRemaining(hasScrollBody: false, child: AppLoadingView()),
      ]);
    }

    final allAccounts = accountState.accounts;
    final visible = accountState.visibleAccounts;

    // Categories that hold at least one account, with their counts.
    final counts = <int, int>{};
    for (final a in allAccounts) {
      counts[a.categoryId] = (counts[a.categoryId] ?? 0) + 1;
    }
    final nonEmptyCategories =
        categoryState.categories.where((c) => counts.containsKey(c.id)).toList();

    final slivers = <Widget>[header];

    if (allAccounts.isEmpty) {
      slivers.add(SliverFillRemaining(
        hasScrollBody: false,
        child: BuildEmptyWidget(
          title: l10n.homeScreenEmptyTitle,
          subTitle: l10n.homeScreenEmptySubtitle,
          actionLabel: l10n.homeAddAccount,
          actionIcon: AppIcons.add,
          onAction: () => AccountActions.openForm(context),
        ),
      ));
    } else {
      slivers.addAll([
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.xs, AppSpacing.screen, 0),
            child: AppSearchField(
              controller: _searchController,
              hintText: l10n.homeScreenSearchHint,
              onChanged: context.read<AccountCubit>().searchAccounts,
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.lg, AppSpacing.screen, 0),
            child: VaultInsightsCard(
              insights: accountState.insights,
              accountCount: allAccounts.length,
              categoryCount: nonEmptyCategories.length,
              activeFilter: accountState.securityFilter,
              onFilter: context.read<AccountCubit>().setSecurityFilter,
              onUnlock: _unlockForInsights,
            ),
          ),
        ),
        if (nonEmptyCategories.length > 1)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: AppSpacing.lg),
              child: CategoryFilterChips(
                categories: nonEmptyCategories,
                counts: counts,
                totalCount: allAccounts.length,
                selectedCategoryId: accountState.activeCategoryId,
                onSelected: context.read<AccountCubit>().filterByCategory,
              ),
            ),
          ),
        if (accountState.securityFilter != SecurityFilter.none)
          SliverToBoxAdapter(
            child: _ActiveFilterBanner(
              label: accountState.securityFilter == SecurityFilter.weak
                  ? l10n.filterWeakActive
                  : l10n.filterReusedActive,
              onClear: () =>
                  context.read<AccountCubit>().setSecurityFilter(SecurityFilter.none),
            ),
          ),
        const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.sm)),
        if (visible.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: BuildEmptyWidget(
              icon: AppIcons.search,
              title: l10n.homeNoResultsTitle,
              subTitle: accountState.query.isNotEmpty
                  ? l10n.homeScreenNoResults(accountState.query)
                  : l10n.homeNoResultsSubtitle,
            ),
          )
        else
          SliverAccountList(
            accounts: visible,
            categories: categoryState.categories,
            insights: accountState.insights,
            expandGroups:
                accountState.query.isNotEmpty || accountState.securityFilter != SecurityFilter.none,
          ),
      ]);
    }

    return GestureDetector(
      onHorizontalDragEnd: (d) =>
          _onHorizontalSwipe(d, nonEmptyCategories, accountState.activeCategoryId),
      child: RefreshIndicator(
        onRefresh: _refresh,
        edgeOffset: 64,
        child: ResponsiveCenter(
          child: CustomScrollView(
            controller: _scrollController,
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: slivers,
          ),
        ),
      ),
    );
  }
}

class _ActiveFilterBanner extends StatelessWidget {
  final String label;
  final VoidCallback onClear;
  const _ActiveFilterBanner({required this.label, required this.onClear});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.screen, AppSpacing.md, AppSpacing.screen, 0),
      child: Container(
        padding: const EdgeInsetsDirectional.fromSTEB(14, 4, 4, 4),
        decoration: BoxDecoration(
          color: palette.warningContainer,
          borderRadius: AppRadius.mdAll,
        ),
        child: Row(
          children: [
            Icon(AppIcons.filter, size: 18, color: palette.warning),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(label,
                  style: context.textStyles.labelLarge?.copyWith(color: palette.warning)),
            ),
            TextButton(
              onPressed: onClear,
              style: TextButton.styleFrom(foregroundColor: palette.warning),
              child: Text(AppLocalizations.of(context)!.actionClear),
            ),
          ],
        ),
      ),
    );
  }
}

