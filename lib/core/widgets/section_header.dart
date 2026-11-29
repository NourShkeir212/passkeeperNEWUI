import 'package:flutter/material.dart';

import '../theme/app_palette.dart';
import '../theme/app_tokens.dart';

/// A small all-caps label above a group of content, with an optional count
/// badge and trailing widget.
class SectionHeader extends StatelessWidget {
  final String title;
  final int? count;
  final Widget? trailing;
  final EdgeInsetsGeometry padding;
  final Color? color;

  const SectionHeader({
    super.key,
    required this.title,
    this.count,
    this.trailing,
    this.padding = const EdgeInsetsDirectional.fromSTEB(4, AppSpacing.xxl, 4, AppSpacing.sm),
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final labelColor = color ?? palette.textSecondary;
    return Padding(
      padding: padding,
      child: Row(
        children: [
          Flexible(
            child: Text(
              title.toUpperCase(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.textStyles.labelSmall?.copyWith(
                color: labelColor,
                letterSpacing: 1.1,
              ),
            ),
          ),
          if (count != null) ...[
            const SizedBox(width: AppSpacing.sm),
            CountBadge(count: count!),
          ],
          const Spacer(),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

/// A compact rounded number badge.
class CountBadge extends StatelessWidget {
  final int count;
  final bool emphasized;

  const CountBadge({super.key, required this.count, this.emphasized = false});

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: emphasized ? scheme.primary : scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        '$count',
        style: context.textStyles.labelSmall?.copyWith(
          color: emphasized ? scheme.onPrimary : context.palette.textSecondary,
          letterSpacing: 0,
        ),
      ),
    );
  }
}
