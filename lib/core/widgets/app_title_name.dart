import 'package:flutter/material.dart';

import '../../generated/assets.dart';
import '../theme/app_palette.dart';

/// The "PassKeeper" wordmark. "Pass" is drawn in the primary colour.
class AppTitleNameWidget extends StatelessWidget {
  final double? fontSize;

  const AppTitleNameWidget({super.key, this.fontSize});

  @override
  Widget build(BuildContext context) {
    final size = fontSize ?? 24.0;
    final base = context.textStyles.headlineMedium?.copyWith(
      fontSize: size,
      fontWeight: FontWeight.w800,
      letterSpacing: -0.04 * size,
      height: 1.1,
    );
    return Directionality(
      // The brand name always reads left-to-right, even in Arabic.
      textDirection: TextDirection.ltr,
      child: RichText(
        overflow: TextOverflow.ellipsis,
        maxLines: 1,
        text: TextSpan(
          style: base,
          children: [
            TextSpan(text: 'Pass', style: TextStyle(color: context.colors.primary)),
            const TextSpan(text: 'Keeper'),
          ],
        ),
      ),
    );
  }
}

/// The app logo in a rounded tile with a soft brand glow.
class BrandMark extends StatelessWidget {
  final double size;
  const BrandMark({super.key, this.size = 72});

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(size * 0.28);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: context.colors.primary.withValues(alpha: context.isDark ? 0.35 : 0.28),
            blurRadius: size * 0.45,
            offset: Offset(0, size * 0.12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Image.asset(Assets.logoLogo, fit: BoxFit.cover),
      ),
    );
  }
}
