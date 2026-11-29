import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_slidable/flutter_slidable.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/section_header.dart';
import '../../../model/account_model.dart';
import '../../../model/category_model.dart';
import '../logic/vault_insights.dart';
import 'service_group_card.dart';

/// One category of the list: its header and its service groups.
class _CategorySection {
  final Category category;
  final List<MapEntry<String, List<Account>>> services;
  final int accountCount;

  _CategorySection(this.category, this.services, this.accountCount);
}

/// The grouped account list (category, then service, then accounts) as slivers.
///
/// Grouping runs once per data change in [_buildSections], not on every frame.
class SliverAccountList extends StatefulWidget {
  final List<Account> accounts;
  final List<Category> categories;
  final VaultInsights? insights;

  /// Expands multi-account groups, for example while searching.
  final bool expandGroups;

  const SliverAccountList({
    super.key,
    required this.accounts,
    required this.categories,
    required this.insights,
    this.expandGroups = false,
  });

  @override
  State<SliverAccountList> createState() => _SliverAccountListState();
}

class _SliverAccountListState extends State<SliverAccountList> {
  late List<_CategorySection> _sections = _buildSections();

  @override
  void didUpdateWidget(covariant SliverAccountList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.accounts, widget.accounts) ||
        !identical(oldWidget.categories, widget.categories)) {
      _sections = _buildSections();
    }
  }

  List<_CategorySection> _buildSections() {
    final byCategory = groupBy(widget.accounts, (Account a) => a.categoryId);
    final sections = <_CategorySection>[];
    for (final category in widget.categories) {
      final accounts = byCategory[category.id];
      if (accounts == null || accounts.isEmpty) continue;
      final services = groupBy(accounts, (Account a) => a.serviceName).entries.toList();
      sections.add(_CategorySection(category, services, accounts.length));
    }
    return sections;
  }

  @override
  Widget build(BuildContext context) {
    return SlidableAutoCloseBehavior(
      child: SliverPadding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.screen, 0, AppSpacing.screen, 120),
        sliver: SliverList.builder(
          itemCount: _sections.length,
          itemBuilder: (context, index) {
            final section = _sections[index];
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionHeader(
                  title: section.category.name,
                  count: section.accountCount,
                  padding: EdgeInsetsDirectional.fromSTEB(
                      4, index == 0 ? AppSpacing.sm : AppSpacing.xl, 4, AppSpacing.md),
                ),
                for (final service in section.services)
                  ServiceGroupCard(
                    key: ValueKey('${section.category.id}-${service.key}'),
                    serviceName: service.key,
                    categoryId: section.category.id!,
                    accounts: service.value,
                    insights: widget.insights,
                    initiallyExpanded: widget.expandGroups,
                  ),
              ],
            )
                .animate()
                .fadeIn(duration: AppDurations.medium, delay: (30 * index.clamp(0, 8)).ms)
                .slideY(begin: 0.03, curve: AppDurations.curve);
          },
        ),
      ),
    );
  }
}
