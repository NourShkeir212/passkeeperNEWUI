import 'package:equatable/equatable.dart';

import '../../../core/utils/password_strength.dart';
import '../../../model/account_model.dart';

/// Password-health summary of the open vault.
///
/// Only account ids are stored. Decrypted passwords are never kept in state.
class VaultInsights extends Equatable {
  final int totalAccounts;
  final Set<int> weakIds;
  final Set<int> reusedIds;

  const VaultInsights({
    required this.totalAccounts,
    required this.weakIds,
    required this.reusedIds,
  });

  /// Accounts with a weak password, a reused password, or both.
  int get atRiskCount => weakIds.union(reusedIds).length;

  /// 0–100. The share of accounts that are neither weak nor reused.
  int get score {
    if (totalAccounts == 0) return 100;
    return (((totalAccounts - atRiskCount) / totalAccounts) * 100).round();
  }

  /// Builds the summary. [decrypt] returns the plain password, or `null` if
  /// it cannot be decrypted. Such accounts are skipped, not counted as weak.
  static VaultInsights compute(
    List<Account> accounts,
    String? Function(String encrypted) decrypt,
  ) {
    final weak = <int>{};
    final byPassword = <String, List<int>>{};

    for (final account in accounts) {
      final id = account.id;
      if (id == null) continue;
      final plain = decrypt(account.password);
      if (plain == null) continue;
      if (PasswordStrength.isWeak(plain)) weak.add(id);
      byPassword.putIfAbsent(plain, () => []).add(id);
    }

    final reused = <int>{
      for (final ids in byPassword.values)
        if (ids.length > 1) ...ids,
    };

    return VaultInsights(
      totalAccounts: accounts.length,
      weakIds: weak,
      reusedIds: reused,
    );
  }

  @override
  List<Object?> get props => [totalAccounts, weakIds, reusedIds];
}
