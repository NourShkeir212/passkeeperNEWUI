import 'package:flutter/material.dart';

/// Spacing scale (4pt grid). Use these instead of magic numbers.
class AppSpacing {
  AppSpacing._();

  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;
  static const double huge = 48;

  /// Horizontal padding used by every screen.
  static const double screen = 20;

  static const EdgeInsets screenPadding =
      EdgeInsets.symmetric(horizontal: screen);
}

/// Corner radius scale.
class AppRadius {
  AppRadius._();

  static const double xs = 6;
  static const double sm = 10;
  static const double md = 14;
  static const double lg = 18;
  static const double xl = 24;
  static const double xxl = 32;
  static const double pill = 999;

  static BorderRadius get smAll => BorderRadius.circular(sm);
  static BorderRadius get mdAll => BorderRadius.circular(md);
  static BorderRadius get lgAll => BorderRadius.circular(lg);
  static BorderRadius get xlAll => BorderRadius.circular(xl);
}

/// Animation durations and curves used across the app.
class AppDurations {
  AppDurations._();

  static const Duration fast = Duration(milliseconds: 150);
  static const Duration medium = Duration(milliseconds: 250);
  static const Duration slow = Duration(milliseconds: 400);

  static const Curve curve = Curves.easeOutCubic;
}

/// Layout breakpoints and maximum content widths.
class AppBreakpoints {
  AppBreakpoints._();

  /// At or above this width the app switches to a navigation rail.
  static const double expanded = 840;

  /// Max width of scrollable content such as lists and settings.
  static const double contentMaxWidth = 760;

  /// Max width of forms and auth cards.
  static const double formMaxWidth = 480;
}
