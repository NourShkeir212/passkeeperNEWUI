import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/services/database_services.dart';
import '../../../../core/services/encryption_service.dart';
import '../../../../core/services/session_manager.dart';
import '../../../../model/account_model.dart';
import '../../logic/account_filter.dart';
import '../../logic/vault_insights.dart';
import 'states.dart';

class AccountCubit extends Cubit<AccountState> {
  final DatabaseService _databaseService;
  final EncryptionService _encryptionService;

  AccountCubit(this._databaseService, {EncryptionService? encryptionService})
      : _encryptionService = encryptionService ?? EncryptionService(),
        super(AccountInitial());

  Future<void> persistAccountReorder(List<Account> reorderedGroup) async {
    try {
      for (int i = 0; i < reorderedGroup.length; i++) {
        reorderedGroup[i] = reorderedGroup[i].copyWith(accountOrder: i);
      }
      await _databaseService.updateAccountOrder(reorderedGroup);
    } catch (e) {
      // If saving fails, reload so the UI shows the order stored in the database.
      await loadAccounts(showLoading: false);
    }
  }

  /// Loads the accounts of the open vault and keeps the active filters.
  Future<void> loadAccounts({bool showLoading = true}) async {
    final previous = state is AccountLoaded ? state as AccountLoaded : null;

    try {
      if (showLoading || previous == null) {
        emit(AccountLoading());
      }

      final userId = SessionManager.currentVaultUserId;
      if (userId == null) {
        emit(const AccountLoaded([]));
        return;
      }

      final profileTag = SessionManager.currentSessionProfileTag;
      final allAccounts = await _databaseService.getAccounts(userId, profileTag);

      // Drop a category filter whose category no longer has any accounts.
      int? categoryId = previous?.activeCategoryId;
      if (categoryId != null && !allAccounts.any((a) => a.categoryId == categoryId)) {
        categoryId = null;
      }

      _emitLoaded(
        allAccounts,
        categoryId: categoryId,
        query: previous?.query ?? '',
        securityFilter: previous?.securityFilter ?? SecurityFilter.none,
        insights: _computeInsights(allAccounts),
      );
    } catch (e) {
      emit(AccountFailure(e.toString()));
    }
  }

  /// Recomputes the password-health summary, for example right after the
  /// user unlocked the vault from a prompt.
  void refreshInsights() {
    final current = state;
    if (current is! AccountLoaded) return;
    _emitLoaded(
      current.accounts,
      categoryId: current.activeCategoryId,
      query: current.query,
      securityFilter: current.securityFilter,
      insights: _computeInsights(current.accounts),
    );
  }

  void filterByCategory(int? categoryId) {
    final current = state;
    if (current is! AccountLoaded) return;
    _emitLoaded(
      current.accounts,
      categoryId: categoryId,
      query: current.query,
      securityFilter: current.securityFilter,
      insights: current.insights,
    );
  }

  /// Filters the list by service name or username.
  void searchAccounts(String query) {
    final current = state;
    if (current is! AccountLoaded) return;
    _emitLoaded(
      current.accounts,
      categoryId: current.activeCategoryId,
      query: query,
      securityFilter: current.securityFilter,
      insights: current.insights,
    );
  }

  /// Shows only weak or reused passwords. Pass [SecurityFilter.none] to clear.
  void setSecurityFilter(SecurityFilter filter) {
    final current = state;
    if (current is! AccountLoaded) return;
    _emitLoaded(
      current.accounts,
      categoryId: current.activeCategoryId,
      query: current.query,
      securityFilter: filter,
      insights: current.insights,
    );
  }

  Future<void> addAccount(Account newAccount) async {
    try {
      await _databaseService.insertAccount(newAccount);
      await loadAccounts(showLoading: false);
    } catch (e) {
      emit(AccountFailure(e.toString()));
    }
  }

  Future<void> updateAccount(Account account) async {
    try {
      await _databaseService.updateAccount(account);
      await loadAccounts(showLoading: false);
    } catch (e) {
      emit(AccountFailure(e.toString()));
    }
  }

  /// Deletes an account. When it was the last account of its category, the
  /// category is deleted too.
  Future<void> deleteAccount(int accountId) async {
    try {
      final accountToDelete = await _databaseService.getAccountById(accountId);
      if (accountToDelete == null) return;

      final categoryId = accountToDelete.categoryId;
      await _databaseService.deleteAccount(accountId);

      final remainingAccounts = await _databaseService.countAccountsInCategory(categoryId);
      if (remainingAccounts == 0) {
        await _databaseService.deleteCategory(categoryId);
      }

      await loadAccounts(showLoading: false);
    } catch (e) {
      emit(AccountFailure(e.toString()));
    }
  }

  VaultInsights? _computeInsights(List<Account> accounts) {
    if (!_encryptionService.isInitialized) return null;
    return VaultInsights.compute(accounts, _encryptionService.tryDecryptText);
  }

  void _emitLoaded(
    List<Account> accounts, {
    required int? categoryId,
    required String query,
    required SecurityFilter securityFilter,
    required VaultInsights? insights,
  }) {
    // A health filter cannot apply while the vault is locked.
    final effectiveSecurity = insights == null ? SecurityFilter.none : securityFilter;
    emit(AccountLoaded(
      accounts,
      filteredAccounts: applyAccountFilters(
        accounts,
        categoryId: categoryId,
        query: query,
        securityFilter: effectiveSecurity,
        insights: insights,
      ),
      activeCategoryId: categoryId,
      query: query,
      securityFilter: effectiveSecurity,
      insights: insights,
    ));
  }
}
