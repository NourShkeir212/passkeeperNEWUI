import 'package:equatable/equatable.dart';

import '../../../../model/account_model.dart';
import '../../logic/vault_insights.dart';

abstract class AccountState extends Equatable {
  const AccountState();
  @override
  List<Object?> get props => [];
}

class AccountInitial extends AccountState {}

class AccountLoading extends AccountState {}

/// Narrows the list to accounts with password problems.
enum SecurityFilter { none, weak, reused }

class AccountLoaded extends AccountState {
  /// Every account of the open vault, in display order.
  final List<Account> accounts;

  /// The accounts left after the active filters, or `null` when no filter is
  /// active (show [accounts]).
  final List<Account>? filteredAccounts;
  final int? activeCategoryId;
  final String query;
  final SecurityFilter securityFilter;

  /// Password-health summary. `null` while the vault key is not in memory.
  final VaultInsights? insights;

  const AccountLoaded(
    this.accounts, {
    this.filteredAccounts,
    this.activeCategoryId,
    this.query = '',
    this.securityFilter = SecurityFilter.none,
    this.insights,
  });

  /// The list the UI should render.
  List<Account> get visibleAccounts => filteredAccounts ?? accounts;

  bool get hasActiveFilters =>
      activeCategoryId != null || query.isNotEmpty || securityFilter != SecurityFilter.none;

  @override
  List<Object?> get props =>
      [accounts, filteredAccounts, activeCategoryId, query, securityFilter, insights];
}

class AccountFailure extends AccountState {
  final String error;
  const AccountFailure(this.error);
  @override
  List<Object> get props => [error];
}
