import '../../../model/account_model.dart';
import '../cubit/account_cubit/states.dart';
import 'vault_insights.dart';

/// Applies the home-screen filters (category, search text, password health).
///
/// Returns `null` when no filter is active, meaning "show every account".
List<Account>? applyAccountFilters(
  List<Account> accounts, {
  int? categoryId,
  String query = '',
  SecurityFilter securityFilter = SecurityFilter.none,
  VaultInsights? insights,
}) {
  final normalizedQuery = query.trim().toLowerCase();
  final securityIds = switch (securityFilter) {
    SecurityFilter.weak => insights?.weakIds,
    SecurityFilter.reused => insights?.reusedIds,
    SecurityFilter.none => null,
  };

  if (categoryId == null && normalizedQuery.isEmpty && securityIds == null) {
    return null;
  }

  return accounts.where((account) {
    if (categoryId != null && account.categoryId != categoryId) return false;
    if (securityIds != null && !securityIds.contains(account.id)) return false;
    if (normalizedQuery.isNotEmpty) {
      final service = account.serviceName.toLowerCase();
      final username = account.username.toLowerCase();
      if (!service.contains(normalizedQuery) && !username.contains(normalizedQuery)) {
        return false;
      }
    }
    return true;
  }).toList();
}
