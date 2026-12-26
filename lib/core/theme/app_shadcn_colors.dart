import 'package:flutter/material.dart';

/// shadcn-ui inspired color tokens for Kingdom Quest.
///
/// shadcn-ui uses a neutral slate/gray base with a single accent color.
/// All colors target WCAG AA+ contrast ratios.
///
/// Light mode: slate-50 background, slate-900 foreground, terracotta accent.
/// Dark mode: slate-950 background, slate-50 foreground, terracotta accent.
class ShadcnColors {
  ShadcnColors._();

  // ─────────────────────────────────────────────
  // LIGHT MODE — shadcn neutral slate palette
  // ─────────────────────────────────────────────

  /// Background — page level (slate-50)
  static const Color background = Color(0xFFF8FAFC);

  /// Foreground — primary text (slate-900)
  static const Color foreground = Color(0xFF0F172A);

  /// Card — surface with border (slate-100-ish, near-white)
  static const Color card = Color(0xFFFFFFFF);

  /// Card foreground — text on card
  static const Color cardForeground = Color(0xFF0F172A);

  /// Popover / elevated surface
  static const Color popover = Color(0xFFFFFFFF);

  /// Popover foreground
  static const Color popoverForeground = Color(0xFF0F172A);

  /// Primary — terracotta accent (shadcn primary)
  static const Color primary = Color(0xFFB8614A);

  /// Primary foreground — text on primary
  static const Color primaryForeground = Color(0xFFFFFFFF);

  /// Secondary — muted surface (slate-200)
  static const Color secondary = Color(0xFFE2E8F0);

  /// Secondary foreground — text on secondary
  static const Color secondaryForeground = Color(0xFF0F172A);

  /// Muted — subtle surface (slate-100)
  static const Color muted = Color(0xFFF1F5F9);

  /// Muted foreground — secondary text (slate-500)
  static const Color mutedForeground = Color(0xFF64748B);

  /// Accent — slightly stronger muted (slate-200)
  static const Color accent = Color(0xFFE2E8F0);

  /// Accent foreground
  static const Color accentForeground = Color(0xFF0F172A);

  /// Destructive — red (slate-adjacent)
  static const Color destructive = Color(0xFFEF4444);

  /// Destructive foreground
  static const Color destructiveForeground = Color(0xFFFFFFFF);

  /// Border — 1px slate-200 (shadcn signature)
  static const Color border = Color(0xFFE2E8F0);

  /// Input background
  static const Color input = Color(0xFFFFFFFF);

  /// Ring — focus ring color (primary with alpha)
  static const Color ring = Color(0xFFB8614A);

  // ─────────────────────────────────────────────
  // DARK MODE — shadcn dark slate palette
  // ─────────────────────────────────────────────

  /// Background — page level (slate-950)
  static const Color backgroundDark = Color(0xFF020617);

  /// Foreground — primary text (slate-50)
  static const Color foregroundDark = Color(0xFFF8FAFC);

  /// Card — surface (slate-900)
  static const Color cardDark = Color(0xFF0F172A);

  /// Card foreground
  static const Color cardForegroundDark = Color(0xFFF8FAFC);

  /// Popover
  static const Color popoverDark = Color(0xFF0F172A);

  /// Popover foreground
  static const Color popoverForegroundDark = Color(0xFFF8FAFC);

  /// Primary — terracotta (lighter for dark mode)
  static const Color primaryDark = Color(0xFFC7784E);

  /// Primary foreground dark
  static const Color primaryForegroundDark = Color(0xFF020617);

  /// Secondary dark (slate-800)
  static const Color secondaryDark = Color(0xFF1E293B);

  /// Secondary foreground dark
  static const Color secondaryForegroundDark = Color(0xFFF8FAFC);

  /// Muted dark (slate-800)
  static const Color mutedDark = Color(0xFF1E293B);

  /// Muted foreground dark (slate-400)
  static const Color mutedForegroundDark = Color(0xFF94A3B8);

  /// Accent dark (slate-800)
  static const Color accentDark = Color(0xFF1E293B);

  /// Accent foreground dark
  static const Color accentForegroundDark = Color(0xFFF8FAFC);

  /// Destructive dark
  static const Color destructiveDark = Color(0xFFEF4444);

  /// Destructive foreground dark
  static const Color destructiveForegroundDark = Color(0xFFFFFFFF);

  /// Border dark (slate-800)
  static const Color borderDark = Color(0xFF1E293B);

  /// Input dark
  static const Color inputDark = Color(0xFF0F172A);

  /// Ring dark
  static const Color ringDark = Color(0xFFC7784E);

  // ─────────────────────────────────────────────
  // SEMANTIC HELPERS
  // ─────────────────────────────────────────────

  /// Returns the background color for the given brightness.
  static Color backgroundOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? backgroundDark
          : background;

  /// Returns the foreground color for the given brightness.
  static Color foregroundOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? foregroundDark
          : foreground;

  /// Returns the card color for the given brightness.
  static Color cardOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? cardDark : card;

  /// Returns the border color for the given brightness.
  static Color borderOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? borderDark : border;

  /// Returns the input color for the given brightness.
  static Color inputOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? inputDark : input;

  /// Returns the muted color for the given brightness.
  static Color mutedOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? mutedDark : muted;

  /// Returns the muted foreground color for the given brightness.
  static Color mutedForegroundOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? mutedForegroundDark
          : mutedForeground;

  /// Returns the secondary color for the given brightness.
  static Color secondaryOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? secondaryDark : secondary;

  /// Returns the primary color for the given brightness.
  static Color primaryOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? primaryDark : primary;

  /// Returns the ring color for the given brightness.
  static Color ringOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? ringDark : ring;
}
