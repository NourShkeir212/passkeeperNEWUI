import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_palette.dart';

/// A rounded square showing the initials of a service, tinted with a colour
/// that is stable for that service name.
class ServiceAvatar extends StatelessWidget {
  final String name;
  final double size;

  const ServiceAvatar({super.key, required this.name, this.size = 44});

  static Color colorFor(String name) {
    final normalized = name.trim().toLowerCase();
    if (normalized.isEmpty) return AppColors.avatarPalette.first;
    var hash = 0;
    for (final unit in normalized.codeUnits) {
      hash = (hash * 31 + unit) & 0x7fffffff;
    }
    return AppColors.avatarPalette[hash % AppColors.avatarPalette.length];
  }

  static String initialsFor(String name) {
    final words = name
        .trim()
        .split(RegExp(r'[\s._\-@]+'))
        .where((w) => w.isNotEmpty)
        .toList();
    if (words.isEmpty) return '?';
    if (words.length == 1) {
      final w = words.first;
      final chars = w.characters;
      return (chars.length >= 2 ? chars.take(2).toString() : chars.first)
          .toUpperCase();
    }
    return (words[0].characters.first + words[1].characters.first).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final color = colorFor(name);
    final isDark = context.isDark;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.22 : 0.12),
        borderRadius: BorderRadius.circular(size * 0.3),
        border: Border.all(color: color.withValues(alpha: isDark ? 0.35 : 0.18)),
      ),
      child: Text(
        initialsFor(name),
        maxLines: 1,
        style: TextStyle(
          color: isDark ? Color.lerp(color, Colors.white, 0.45) : color,
          fontWeight: FontWeight.w800,
          fontSize: size * 0.36,
          letterSpacing: -0.3,
          height: 1,
        ),
      ),
    );
  }
}

/// A tinted rounded square holding an icon. Used in settings rows and stats.
class IconBadge extends StatelessWidget {
  final IconData icon;
  final Color? color;
  final double size;

  const IconBadge({super.key, required this.icon, this.color, this.size = 38});

  @override
  Widget build(BuildContext context) {
    final tint = color ?? context.colors.primary;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: tint.withValues(alpha: context.isDark ? 0.18 : 0.10),
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      child: Icon(icon, color: tint, size: size * 0.52),
    );
  }
}
