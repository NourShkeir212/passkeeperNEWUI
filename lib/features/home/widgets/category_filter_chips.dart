import 'package:flutter/material.dart';

import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../model/category_model.dart';

/// Horizontal category filter. The selection lives in the cubit
/// (`activeCategoryId`), not in this widget, so it survives rebuilds and
/// swipes.
class CategoryFilterChips extends StatefulWidget {
  final List<Category> categories;
  final Map<int, int> counts;
  final int totalCount;
  final int? selectedCategoryId;
  final ValueChanged<int?> onSelected;

  const CategoryFilterChips({
    super.key,
    required this.categories,
    required this.counts,
    required this.totalCount,
    required this.selectedCategoryId,
    required this.onSelected,
  });

  @override
  State<CategoryFilterChips> createState() => _CategoryFilterChipsState();
}

class _CategoryFilterChipsState extends State<CategoryFilterChips> {
  final _keys = <int?, GlobalKey>{};

  GlobalKey _keyFor(int? id) => _keys.putIfAbsent(id, GlobalKey.new);

  @override
  void didUpdateWidget(covariant CategoryFilterChips oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedCategoryId != widget.selectedCategoryId) {
      // Keep the selected chip visible, for example after a swipe.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final ctx = _keys[widget.selectedCategoryId]?.currentContext;
        if (ctx != null && ctx.mounted) {
          Scrollable.ensureVisible(
            ctx,
            alignment: 0.5,
            duration: AppDurations.slow,
            curve: AppDurations.curve,
          );
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
        children: [
          _Chip(
            key: _keyFor(null),
            label: l10n.homeScreenAllChipTitle,
            count: widget.totalCount,
            selected: widget.selectedCategoryId == null,
            onTap: () => widget.onSelected(null),
          ),
          for (final category in widget.categories)
            _Chip(
              key: _keyFor(category.id),
              label: category.name,
              count: widget.counts[category.id] ?? 0,
              selected: widget.selectedCategoryId == category.id,
              onTap: () => widget.onSelected(
                widget.selectedCategoryId == category.id ? null : category.id,
              ),
            ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  const _Chip({
    super.key,
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    final palette = context.palette;
    final fg = selected ? scheme.onPrimary : palette.textPrimary;

    return Padding(
      padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
      child: Semantics(
        selected: selected,
        button: true,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(AppRadius.pill),
            child: AnimatedContainer(
              duration: AppDurations.medium,
              curve: AppDurations.curve,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected ? scheme.primary : scheme.surface,
                borderRadius: BorderRadius.circular(AppRadius.pill),
                border: Border.all(color: selected ? scheme.primary : palette.cardBorder),
                boxShadow: selected ? null : palette.cardShadow,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    style: context.textStyles.labelLarge?.copyWith(color: fg),
                  ),
                  const SizedBox(width: 6),
                  AnimatedContainer(
                    duration: AppDurations.medium,
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                    decoration: BoxDecoration(
                      color: selected
                          ? scheme.onPrimary.withValues(alpha: 0.2)
                          : scheme.surfaceContainer,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    child: Text(
                      '$count',
                      style: context.textStyles.labelSmall?.copyWith(
                        color: selected ? scheme.onPrimary : palette.textSecondary,
                        letterSpacing: 0,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
