import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_svg/svg.dart';

import '../../generated/assets.dart';
import '../theme/app_palette.dart';
import '../theme/app_tokens.dart';
import 'app_button.dart';

/// Empty-state placeholder: illustration, title, message and optional action.
class BuildEmptyWidget extends StatelessWidget {
  final String title;
  final String subTitle;
  final String? actionLabel;
  final IconData? actionIcon;
  final VoidCallback? onAction;

  /// Shows a small icon instead of the illustration.
  final IconData? icon;

  const BuildEmptyWidget({
    super.key,
    required this.title,
    required this.subTitle,
    this.actionLabel,
    this.actionIcon,
    this.onAction,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    // Size from MediaQuery, not LayoutBuilder: this widget is also used inside
    // SliverFillRemaining, which needs intrinsic sizes.
    final illustrationHeight = (MediaQuery.sizeOf(context).width * 0.42).clamp(
      120.0,
      200.0,
    );
    return Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 380),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null)
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: context.colors.primaryContainer,
                        borderRadius: BorderRadius.circular(AppRadius.xl),
                      ),
                      child: Icon(
                        icon,
                        size: 32,
                        color: context.colors.onPrimaryContainer,
                      ),
                    )
                  else
                    SvgPicture.asset(
                      context.isDark
                          ? Assets.svgNoDataDarkMode
                          : Assets.svgNoDataLightMode,
                      height: illustrationHeight,
                    ),
                  const SizedBox(height: AppSpacing.xxl),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: context.textStyles.titleLarge,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    subTitle,
                    textAlign: TextAlign.center,
                    style: context.textStyles.bodyMedium?.copyWith(
                      color: palette.textSecondary,
                    ),
                  ),
                  if (actionLabel != null && onAction != null) ...[
                    const SizedBox(height: AppSpacing.xxl),
                    AppButton(
                      label: actionLabel!,
                      icon: actionIcon,
                      onPressed: onAction,
                      expand: false,
                    ),
                  ],
                ],
              ),
            ),
          ),
        )
        .animate()
        .fadeIn(duration: AppDurations.slow)
        .slideY(begin: 0.04, curve: AppDurations.curve);
  }
}
