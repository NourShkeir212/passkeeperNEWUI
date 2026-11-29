import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/services/clipboard_service.dart';
import '../../../core/services/encryption_service.dart';
import '../../../core/theme/app_icons.dart';
import '../../../core/widgets/app_bottom_sheet.dart';
import '../../../core/widgets/app_dialogs.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../l10n/app_localizations.dart';
import '../../../model/account_model.dart';
import '../../auth/vault_unlock.dart';
import '../../reorder_accounts/reorder_accounts_screen.dart';
import '../cubit/account_cubit/cubit.dart';
import '../cubit/account_cubit/states.dart';
import '../cubit/category_cubit/cubit.dart';
import 'account_details_sheet.dart';
import 'account_form/account_form.dart';

/// Account actions shared by the list, the details sheet and the context
/// menus, so every entry point behaves the same.
class AccountActions {
  AccountActions._();

  /// Opens the add/edit form. Resolves to `true` when the account was saved.
  static Future<bool> openForm(BuildContext context, {Account? account}) async {
    final accountCubit = context.read<AccountCubit>();
    final categoryCubit = context.read<CategoryCubit>();

    final saved = await showAppBottomSheet<bool>(
      context,
      builder: (_) => MultiBlocProvider(
        providers: [
          BlocProvider.value(value: accountCubit),
          BlocProvider.value(value: categoryCubit),
        ],
        child: AccountForm(accountToEdit: account),
      ),
    );

    if (saved == true) {
      await categoryCubit.loadCategories(showLoading: false);
      if (context.mounted) {
        AppSnackbar.success(context, AppLocalizations.of(context)!.feedbackAccountSaved);
      }
      return true;
    }
    return false;
  }

  static Future<void> openDetails(BuildContext context, Account account) {
    final accountCubit = context.read<AccountCubit>();
    final categoryCubit = context.read<CategoryCubit>();
    return showAppBottomSheet<void>(
      context,
      builder: (_) => MultiBlocProvider(
        providers: [
          BlocProvider.value(value: accountCubit),
          BlocProvider.value(value: categoryCubit),
        ],
        child: AccountDetailsSheet(account: account),
      ),
    );
  }

  /// Asks for confirmation, then deletes. Resolves to `true` when deleted.
  static Future<bool> confirmDelete(BuildContext context, Account account) async {
    final l10n = AppLocalizations.of(context)!;
    final accountCubit = context.read<AccountCubit>();
    final categoryCubit = context.read<CategoryCubit>();

    final confirmed = await showAppConfirmDialog(
      context,
      title: l10n.dialogConfirmDeleteTitle,
      message: l10n.dialogConfirmDeleteAccount,
      confirmLabel: l10n.dialogDelete,
      destructive: true,
      icon: AppIcons.delete,
    );
    if (!confirmed || account.id == null) return false;

    await accountCubit.deleteAccount(account.id!);
    // The category may have been removed with its last account.
    await categoryCubit.loadCategories(showLoading: false);
    if (context.mounted) AppSnackbar.success(context, l10n.feedbackAccountDeleted);
    return true;
  }

  /// Decrypts the password and copies it. The clipboard is cleared after 30 s.
  static Future<bool> copyPassword(BuildContext context, Account account) async {
    final unlocked = await ensureVaultUnlocked(context);
    if (!unlocked || !context.mounted) return false;
    _refreshInsightsAfterUnlock(context);

    final plain = EncryptionService().tryDecryptText(account.password);
    if (plain == null) {
      AppSnackbar.error(context, AppLocalizations.of(context)!.errorGeneric);
      return false;
    }
    await ClipboardService.copy(plain, sensitive: true);
    if (context.mounted) {
      AppSnackbar.info(context, AppLocalizations.of(context)!.feedbackPasswordCopied);
    }
    return true;
  }

  static Future<bool> copyText(BuildContext context, String label, String value) async {
    await ClipboardService.copy(value);
    if (context.mounted) {
      AppSnackbar.info(context, AppLocalizations.of(context)!.feedbackCopied(label));
    }
    return true;
  }

  /// Returns the decrypted password, asking to unlock first if needed.
  static Future<String?> revealPassword(BuildContext context, Account account) async {
    final unlocked = await ensureVaultUnlocked(context);
    if (!unlocked || !context.mounted) return null;
    _refreshInsightsAfterUnlock(context);
    return EncryptionService().tryDecryptText(account.password);
  }

  static Future<void> openReorder(
    BuildContext context, {
    required int categoryId,
    required String serviceName,
  }) async {
    final accountCubit = context.read<AccountCubit>();
    await Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => BlocProvider.value(
        value: accountCubit,
        child: ReorderAccountsScreen(categoryId: categoryId, serviceName: serviceName),
      ),
    ));
    await accountCubit.loadAccounts(showLoading: false);
  }

  static void _refreshInsightsAfterUnlock(BuildContext context) {
    final cubit = context.read<AccountCubit>();
    final state = cubit.state;
    // The summary is missing when the vault was locked until a moment ago.
    if (state is AccountLoaded && state.insights == null) {
      cubit.refreshInsights();
    }
  }
}
