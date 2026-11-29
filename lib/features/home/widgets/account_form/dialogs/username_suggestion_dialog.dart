import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/theme/app_palette.dart';
import '../../../../../core/theme/app_tokens.dart';
import '../../../../../core/widgets/app_bottom_sheet.dart';
import '../../../../../core/widgets/section_header.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../../model/account_model.dart';
import '../../../../../model/category_model.dart';
import '../../../cubit/account_cubit/cubit.dart';
import '../../../cubit/account_cubit/states.dart';
import '../../../cubit/category_cubit/cubit.dart';
import '../../../cubit/category_cubit/states.dart';

/// Suggests a username taken from accounts already saved in a chosen
/// category. Resolves to the picked username.
Future<String?> showUsernameSuggestionDialog(BuildContext context) async {
  final categoryState = context.read<CategoryCubit>().state;
  final accountState = context.read<AccountCubit>().state;

  if (categoryState is! CategoryLoaded || accountState is! AccountLoaded) {
    return null;
  }

  final categoriesWithAccounts = categoryState.categories.where((category) {
    return accountState.accounts.any((acc) => acc.categoryId == category.id);
  }).toList();

  return showAppBottomSheet<String>(
    context,
    builder: (ctx) => _SuggestionSheet(
      categories: categoriesWithAccounts,
      accounts: accountState.accounts,
    ),
  );
}

class _SuggestionSheet extends StatefulWidget {
  final List<Category> categories;
  final List<Account> accounts;

  const _SuggestionSheet({required this.categories, required this.accounts});

  @override
  State<_SuggestionSheet> createState() => _SuggestionSheetState();
}

class _SuggestionSheetState extends State<_SuggestionSheet> {
  Category? _selected;

  List<String> _usernamesFor(Category category) => widget.accounts
      .where((a) => a.categoryId == category.id)
      .map((a) => a.username)
      .toSet()
      .toList();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final selected = _selected;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.6,
      maxChildSize: 0.9,
      builder: (context, scrollController) {
        return Column(
          children: [
            const SheetHandle(),
            SheetHeader(
              title: selected == null
                  ? l10n.accountFormSelectCategoryTitle
                  : "${l10n.accountFormSelectEmailTitle} '${selected.name}'",
              leading: selected == null
                  ? null
                  : IconButton(
                      icon: const Icon(AppIcons.back),
                      tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                      onPressed: () => setState(() => _selected = null),
                    ),
            ),
            Expanded(
              child: AnimatedSwitcher(
                duration: AppDurations.medium,
                child: selected == null
                    ? ListView(
                        key: const ValueKey('categories'),
                        controller: scrollController,
                        padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
                        children: [
                          for (final category in widget.categories)
                            _Tile(
                              icon: AppIcons.folder,
                              title: category.name,
                              trailing: CountBadge(count: _usernamesFor(category).length),
                              onTap: () => setState(() => _selected = category),
                            ),
                        ],
                      )
                    : ListView(
                        key: ValueKey('users-${selected.id}'),
                        controller: scrollController,
                        padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
                        children: [
                          for (final username in _usernamesFor(selected))
                            _Tile(
                              icon: AppIcons.user,
                              title: username,
                              onTap: () => Navigator.of(context).pop(username),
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

class _Tile extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget? trailing;
  final VoidCallback onTap;

  const _Tile({required this.icon, required this.title, this.trailing, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: context.colors.primary),
      title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: trailing ?? Icon(AppIcons.chevronEnd, size: 18, color: context.palette.textTertiary),
      onTap: onTap,
    );
  }
}
