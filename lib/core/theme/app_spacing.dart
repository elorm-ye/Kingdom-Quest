/// Kingdom Quest Design System — Spacing & Sizing
/// Strict 4px base grid. All values are multiples of 4.
library;

class AppSpacing {
  AppSpacing._();

  // Base unit
  static const double unit = 4.0;

  // Spacing scale (strict 4px grid)
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 20.0;
  static const double xxl = 24.0;
  static const double xxxl = 32.0;
  static const double huge = 48.0;
  static const double massive = 64.0;

  // Radii — tighter, more intentional
  static const double radiusXs = 6.0;
  static const double radiusSm = 8.0;
  static const double radiusChip = 10.0;
  static const double radiusCard = 14.0;
  static const double radiusSection = 20.0;
  static const double radiusFull = 999.0;

  // Icon sizes
  static const double iconSm = 16.0;
  static const double iconMd = 20.0;
  static const double iconLg = 24.0;
  static const double iconXl = 32.0;
  static const double iconHuge = 48.0;

  // Component heights
  static const double buttonHeight = 48.0;
  static const double inputHeight = 48.0;
  static const double appBarHeight = 56.0;
  static const double bottomNavHeight = 68.0;
  static const double cardMinHeight = 80.0;
}

