import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/app_title_name.dart';

/// Shared layout of the sign-in, sign-up and lock screens: a branded header
/// with a soft gradient glow, then a centered, width-limited form.
class AuthScaffold extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget child;
  final Widget? footer;
  final Widget? leading;

  const AuthScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
    this.footer,
    this.leading,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = context.colors;
    final palette = context.palette;

    return Scaffold(
      body: Stack(
        children: [
          // Decorative glow behind the header.
          PositionedDirectional(
            top: -160,
            start: -80,
            end: -80,
            child: IgnorePointer(
              child: Container(
                height: 380,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      scheme.primary.withValues(alpha: context.isDark ? 0.22 : 0.14),
                      scheme.primary.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xxl, vertical: AppSpacing.xxl),
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: AppBreakpoints.formMaxWidth),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (leading != null) Align(alignment: AlignmentDirectional.centerStart, child: leading),
                      Center(
                        child: const BrandMark(size: 76)
                            .animate()
                            .fadeIn(duration: AppDurations.slow)
                            .scale(begin: const Offset(0.85, 0.85), curve: Curves.easeOutBack),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      const Center(child: AppTitleNameWidget(fontSize: 22))
                          .animate()
                          .fadeIn(delay: 80.ms),
                      const SizedBox(height: AppSpacing.xxxl),
                      Text(title, style: context.textStyles.headlineMedium)
                          .animate()
                          .fadeIn(delay: 150.ms)
                          .slideY(begin: 0.2, curve: AppDurations.curve),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        subtitle,
                        style: context.textStyles.bodyMedium?.copyWith(color: palette.textSecondary),
                      ).animate().fadeIn(delay: 220.ms),
                      const SizedBox(height: AppSpacing.xxl),
                      child
                          .animate()
                          .fadeIn(delay: 300.ms, duration: AppDurations.slow)
                          .slideY(begin: 0.06, curve: AppDurations.curve),
                      if (footer != null) ...[
                        const SizedBox(height: AppSpacing.lg),
                        footer!.animate().fadeIn(delay: 400.ms),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
