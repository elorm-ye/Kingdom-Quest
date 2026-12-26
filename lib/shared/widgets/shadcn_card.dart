import 'package:flutter/material.dart';
import '../../core/theme/app_shadcn_colors.dart';
import '../../core/theme/app_spacing.dart';

/// shadcn-ui inspired Card.
///
/// shadcn cards use a 1px border with a subtle background instead of
/// heavy elevation shadows. This creates a clean, layered look.
class ShadcnCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final bool bordered;
  final double? radius;
  final Color? color;
  final VoidCallback? onTap;

  const ShadcnCard({
    super.key,
    required this.child,
    this.padding,
    this.bordered = true,
    this.radius,
    this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cardColor = color ?? ShadcnColors.cardOf(context);
    final borderColor = ShadcnColors.borderOf(context);
    final effectiveRadius = radius ?? AppSpacing.radiusCard;

    Widget widget = Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(effectiveRadius),
        border: bordered ? Border.all(color: borderColor, width: 1) : null,
      ),
      child: child,
    );

    if (padding != null) {
      widget = Padding(padding: padding!, child: widget);
    }

    if (onTap != null) {
      widget = InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(effectiveRadius),
        child: widget,
      );
    }

    return widget;
  }
}

/// A header section inside a shadcn card, with optional title and description.
class ShadcnCardHeader extends StatelessWidget {
  final Widget? title;
  final Widget? description;

  const ShadcnCardHeader({super.key, this.title, this.description});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null) ...[
          title!,
          const SizedBox(height: AppSpacing.xs),
        ],
        // ignore: use_null_aware_elements
        if (description != null) description!,
      ],
    );
  }
}

/// A footer section inside a shadcn card.
class ShadcnCardFooter extends StatelessWidget {
  final Widget child;

  const ShadcnCardFooter({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return child;
  }
}

/// A title text inside a shadcn card header.
class ShadcnCardTitle extends StatelessWidget {
  final String text;
  final TextStyle? style;

  const ShadcnCardTitle({super.key, required this.text, this.style});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Text(
      text,
      style: style ?? textTheme.titleMedium?.copyWith(
        color: ShadcnColors.foregroundOf(context),
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

/// A description text inside a shadcn card header.
class ShadcnCardDescription extends StatelessWidget {
  final String text;
  final TextStyle? style;

  const ShadcnCardDescription({super.key, required this.text, this.style});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Text(
      text,
      style: style ??
          textTheme.bodySmall?.copyWith(
            color: ShadcnColors.mutedForegroundOf(context),
          ),
    );
  }
}
