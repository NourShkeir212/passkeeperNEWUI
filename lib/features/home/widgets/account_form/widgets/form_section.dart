import 'package:flutter/material.dart';

import '../../../../../core/theme/app_icons.dart';
import '../../../../../core/theme/app_palette.dart';
import '../../../../../core/theme/app_tokens.dart';

/// A titled group of form fields. With [collapsible] the header toggles the
/// content.
class FormSection extends StatefulWidget {
  final String title;
  final IconData icon;
  final Widget child;
  final bool collapsible;
  final bool initiallyExpanded;
  final String? trailingLabel;

  const FormSection({
    super.key,
    required this.title,
    required this.icon,
    required this.child,
    this.collapsible = false,
    this.initiallyExpanded = true,
    this.trailingLabel,
  });

  @override
  State<FormSection> createState() => _FormSectionState();
}

class _FormSectionState extends State<FormSection> {
  late bool _expanded = widget.initiallyExpanded || !widget.collapsible;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final header = Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Row(
        children: [
          Icon(widget.icon, size: 18, color: context.colors.primary),
          const SizedBox(width: AppSpacing.sm),
          Text(
            widget.title.toUpperCase(),
            style: context.textStyles.labelSmall?.copyWith(
              color: palette.textSecondary,
              letterSpacing: 1.1,
            ),
          ),
          if (widget.trailingLabel != null) ...[
            const SizedBox(width: AppSpacing.sm),
            Text(widget.trailingLabel!, style: context.textStyles.bodySmall),
          ],
          const Spacer(),
          if (widget.collapsible)
            AnimatedRotation(
              turns: _expanded ? 0.5 : 0,
              duration: AppDurations.medium,
              child: Icon(AppIcons.chevronDown, size: 18, color: palette.textSecondary),
            ),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.collapsible)
          InkWell(
            borderRadius: AppRadius.smAll,
            onTap: () => setState(() => _expanded = !_expanded),
            child: header,
          )
        else
          header,
        AnimatedCrossFade(
          duration: AppDurations.medium,
          sizeCurve: AppDurations.curve,
          crossFadeState: _expanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
          firstChild: const SizedBox(width: double.infinity),
          secondChild: widget.child,
        ),
        const SizedBox(height: AppSpacing.sm),
      ],
    );
  }
}
