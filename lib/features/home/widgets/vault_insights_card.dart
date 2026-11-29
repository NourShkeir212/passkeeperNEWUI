import 'package:flutter/material.dart';

import '../../../core/theme/app_icons.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../cubit/account_cubit/states.dart';
import '../logic/vault_insights.dart';

/// Dashboard card at the top of the vault: a security score ring plus
/// tappable counters. Tapping "Weak" or "Reused" filters the list.
class VaultInsightsCard extends StatelessWidget {
  final VaultInsights? insights;
  final int accountCount;
  final int categoryCount;
  final SecurityFilter activeFilter;
  final ValueChanged<SecurityFilter> onFilter;
  final VoidCallback onUnlock;

  const VaultInsightsCard({
    super.key,
    required this.insights,
    required this.accountCount,
    required this.categoryCount,
    required this.activeFilter,
    required this.onFilter,
    required this.onUnlock,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = context.palette;
    final data = insights;

    final scoreColor = data == null
        ? Colors.white
        : data.score >= 80
            ? const Color(0xFF6EE7B7)
            : data.score >= 50
                ? const Color(0xFFFCD34D)
                : const Color(0xFFFCA5A5);

    return Container(
      decoration: BoxDecoration(
        gradient: palette.brandGradient,
        borderRadius: AppRadius.xlAll,
        boxShadow: [
          BoxShadow(
            color: context.colors.primary.withValues(alpha: context.isDark ? 0.0 : 0.22),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Decorative shield watermark.
          PositionedDirectional(
            end: -24,
            top: -18,
            child: Icon(
              AppIcons.shieldBold,
              size: 150,
              color: Colors.white.withValues(alpha: 0.06),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _ScoreRing(
                      score: data?.score,
                      color: scoreColor,
                    ),
                    const SizedBox(width: AppSpacing.lg),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.insightsTitle,
                            style: context.textStyles.titleMedium?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            data == null
                                ? l10n.insightsLocked
                                : data.atRiskCount == 0
                                    ? l10n.insightsAllGood
                                    : l10n.insightsNeedsAttention(data.atRiskCount),
                            style: context.textStyles.bodySmall?.copyWith(
                              color: Colors.white.withValues(alpha: 0.8),
                            ),
                          ),
                          if (data == null) ...[
                            const SizedBox(height: AppSpacing.sm),
                            _UnlockPill(label: l10n.dialogUnlock, onTap: onUnlock),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  children: [
                    _Stat(
                      icon: AppIcons.key,
                      label: l10n.insightsAccounts,
                      value: '$accountCount',
                    ),
                    _Stat(
                      icon: AppIcons.folder,
                      label: l10n.insightsCategories,
                      value: '$categoryCount',
                    ),
                    _Stat(
                      icon: AppIcons.weak,
                      label: l10n.insightsWeak,
                      value: data == null ? '—' : '${data.weakIds.length}',
                      highlight: (data?.weakIds.isNotEmpty ?? false),
                      selected: activeFilter == SecurityFilter.weak,
                      onTap: data == null || data.weakIds.isEmpty
                          ? null
                          : () => onFilter(activeFilter == SecurityFilter.weak
                              ? SecurityFilter.none
                              : SecurityFilter.weak),
                    ),
                    _Stat(
                      icon: AppIcons.reused,
                      label: l10n.insightsReused,
                      value: data == null ? '—' : '${data.reusedIds.length}',
                      highlight: (data?.reusedIds.isNotEmpty ?? false),
                      selected: activeFilter == SecurityFilter.reused,
                      onTap: data == null || data.reusedIds.isEmpty
                          ? null
                          : () => onFilter(activeFilter == SecurityFilter.reused
                              ? SecurityFilter.none
                              : SecurityFilter.reused),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ScoreRing extends StatelessWidget {
  final int? score;
  final Color color;
  const _ScoreRing({required this.score, required this.color});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Semantics(
      label: score == null ? l10n.insightsLocked : '${l10n.insightsScoreLabel}: $score%',
      child: SizedBox(
        width: 64,
        height: 64,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: (score ?? 0) / 100),
          duration: const Duration(milliseconds: 900),
          curve: Curves.easeOutCubic,
          builder: (context, value, _) {
            return Stack(
              fit: StackFit.expand,
              children: [
                CircularProgressIndicator(
                  value: score == null ? 0 : value,
                  strokeWidth: 6,
                  strokeCap: StrokeCap.round,
                  color: color,
                  backgroundColor: Colors.white.withValues(alpha: 0.18),
                ),
                Center(
                  child: score == null
                      ? const Icon(AppIcons.lock, color: Colors.white, size: 24)
                      : Text(
                          '${(value * 100).round()}',
                          style: context.textStyles.titleLarge?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool highlight;
  final bool selected;
  final VoidCallback? onTap;

  const _Stat({
    required this.icon,
    required this.label,
    required this.value,
    this.highlight = false,
    this.selected = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
        child: Material(
          color: Colors.white.withValues(alpha: selected ? 0.26 : 0.10),
          borderRadius: AppRadius.mdAll,
          child: InkWell(
            onTap: onTap,
            borderRadius: AppRadius.mdAll,
            child: AnimatedContainer(
              duration: AppDurations.medium,
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
              decoration: BoxDecoration(
                borderRadius: AppRadius.mdAll,
                border: Border.all(
                  color: Colors.white.withValues(alpha: selected ? 0.7 : 0.0),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(icon, size: 14, color: Colors.white.withValues(alpha: 0.85)),
                      if (highlight) ...[
                        const Spacer(),
                        Container(
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(
                            color: Color(0xFFFCD34D),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    value,
                    style: context.textStyles.titleLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      height: 1,
                    ),
                  ),
                  const SizedBox(height: 2),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      label,
                      maxLines: 1,
                      style: context.textStyles.labelSmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.75),
                        letterSpacing: 0.2,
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

class _UnlockPill extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _UnlockPill({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(AppRadius.pill),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(AppIcons.unlock, size: 16, color: Color(0xFF2D2D82)),
              const SizedBox(width: 6),
              Text(
                label,
                style: context.textStyles.labelLarge?.copyWith(color: const Color(0xFF2D2D82)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
