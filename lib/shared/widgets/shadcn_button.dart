import 'package:flutter/material.dart';
import '../../core/theme/app_shadcn_colors.dart';
import '../../core/theme/app_spacing.dart';

/// shadcn-ui inspired Button.
///
/// Variants:
/// - [ButtonVariant.primary]: filled primary button
/// - [ButtonVariant.destructive]: filled destructive (red) button
/// - [ButtonVariant.outline]: bordered button with transparent bg
/// - [ButtonVariant.secondary]: filled secondary button
/// - [ButtonVariant.ghost]: no border, subtle background on hover
/// - [ButtonVariant.link]: text-only button
enum ButtonVariant { primary, destructive, outline, secondary, ghost, link }

class ShadcnButton extends StatelessWidget {
  final Widget child;
  final VoidCallback? onPressed;
  final ButtonVariant variant;
  final bool disabled;
  final bool loading;
  final EdgeInsetsGeometry? padding;
  final double? radius;
  final IconData? icon;
  final bool iconRight;

  const ShadcnButton({
    super.key,
    required this.child,
    this.onPressed,
    this.variant = ButtonVariant.primary,
    this.disabled = false,
    this.loading = false,
    this.padding,
    this.radius,
    this.icon,
    this.iconRight = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final enabled = onPressed != null && !disabled && !loading;

    Color backgroundColor;
    Color foregroundColor;
    Color? borderColor;
    Color? hoverColor;

    switch (variant) {
      case ButtonVariant.primary:
        backgroundColor = isDark ? ShadcnColors.primaryDark : ShadcnColors.primary;
        foregroundColor = isDark
            ? ShadcnColors.primaryForegroundDark
            : ShadcnColors.primaryForeground;
        break;
      case ButtonVariant.destructive:
        backgroundColor = isDark ? ShadcnColors.destructiveDark : ShadcnColors.destructive;
        foregroundColor = isDark
            ? ShadcnColors.destructiveForegroundDark
            : ShadcnColors.destructiveForeground;
        break;
      case ButtonVariant.outline:
        backgroundColor = Colors.transparent;
        foregroundColor = ShadcnColors.foregroundOf(context);
        borderColor = ShadcnColors.borderOf(context);
        break;
      case ButtonVariant.secondary:
        backgroundColor = isDark ? ShadcnColors.secondaryDark : ShadcnColors.secondary;
        foregroundColor = isDark
            ? ShadcnColors.secondaryForegroundDark
            : ShadcnColors.secondaryForeground;
        break;
      case ButtonVariant.ghost:
        backgroundColor = Colors.transparent;
        foregroundColor = ShadcnColors.foregroundOf(context);
        break;
      case ButtonVariant.link:
        backgroundColor = Colors.transparent;
        foregroundColor = isDark ? ShadcnColors.primaryDark : ShadcnColors.primary;
        break;
    }

    hoverColor = enabled
        ? (backgroundColor == Colors.transparent
            ? ShadcnColors.mutedOf(context).withValues(alpha: 0.5)
            : backgroundColor.withValues(alpha: 0.9))
        : null;

    final effectiveRadius = radius ?? AppSpacing.radiusSm;
    final effectivePadding = padding ??
        const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        );

    Widget content = loading
        ? const SizedBox(
            height: 16,
            width: 16,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation(Colors.white),
            ),
          )
        : child;

    if (icon != null && !iconRight) {
      content = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: foregroundColor),
          const SizedBox(width: AppSpacing.sm),
          content,
        ],
      );
    } else if (icon != null && iconRight) {
      content = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          content,
          const SizedBox(width: AppSpacing.sm),
          Icon(icon, size: 18, color: foregroundColor),
        ],
      );
    }

    Widget button = Container(
      alignment: Alignment.center,
      padding: effectivePadding,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(effectiveRadius),
        border: borderColor != null ? Border.all(color: borderColor, width: 1) : null,
      ),
      child: DefaultTextStyle(
        style: TextStyle(
          color: foregroundColor,
          fontWeight: FontWeight.w500,
          fontSize: 14,
        ),
        child: content,
      ),
    );

    if (!enabled) {
      button = IgnorePointer(
        ignoring: true,
        child: Opacity(opacity: 0.5, child: button),
      );
    } else if (variant == ButtonVariant.ghost || variant == ButtonVariant.link) {
      button = InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(effectiveRadius),
        child: Container(
          padding: effectivePadding,
          decoration: BoxDecoration(
            color: hoverColor,
            borderRadius: BorderRadius.circular(effectiveRadius),
          ),
          child: DefaultTextStyle(
            style: TextStyle(
              color: foregroundColor,
              fontWeight: FontWeight.w500,
              fontSize: 14,
            ),
            child: content,
          ),
        ),
      );
    } else {
      button = InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(effectiveRadius),
        child: Container(
          padding: effectivePadding,
          decoration: BoxDecoration(
            color: hoverColor ?? backgroundColor,
            borderRadius: BorderRadius.circular(effectiveRadius),
            border: borderColor != null ? Border.all(color: borderColor, width: 1) : null,
          ),
          child: DefaultTextStyle(
            style: TextStyle(
              color: foregroundColor,
              fontWeight: FontWeight.w500,
              fontSize: 14,
            ),
            child: content,
          ),
        ),
      );
    }

    // Fill available width, but shrink-wrap inside an unconstrained Row
    // (for example the Forgot password link on the login screen).
    return LayoutBuilder(
      builder: (context, constraints) => SizedBox(
        width: constraints.hasBoundedWidth ? double.infinity : null,
        child: button,
      ),
    );
  }
}

/// A full-width shadcn button.
class ShadcnButtonFull extends StatelessWidget {
  final Widget child;
  final VoidCallback? onPressed;
  final ButtonVariant variant;
  final bool disabled;
  final bool loading;
  final EdgeInsetsGeometry? padding;
  final double? radius;
  final IconData? icon;

  const ShadcnButtonFull({
    super.key,
    required this.child,
    this.onPressed,
    this.variant = ButtonVariant.primary,
    this.disabled = false,
    this.loading = false,
    this.padding,
    this.radius,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return ShadcnButton(
      onPressed: onPressed,
      variant: variant,
      disabled: disabled,
      loading: loading,
      padding: padding,
      radius: radius,
      icon: icon,
      child: child,
    );
  }
}
