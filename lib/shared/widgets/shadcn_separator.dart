import 'package:flutter/material.dart';
import '../../core/theme/app_shadcn_colors.dart';
import '../../core/theme/app_spacing.dart';

/// shadcn-ui inspired Separator.
///
/// A thin horizontal or vertical line used to separate content.
class ShadcnSeparator extends StatelessWidget {
  final bool orientedVertical;
  final String? text;
  final TextStyle? textStyle;
  final EdgeInsetsGeometry? margin;
  final double? thickness;

  const ShadcnSeparator({
    super.key,
    this.orientedVertical = false,
    this.text,
    this.textStyle,
    this.margin,
    this.thickness,
  });

  @override
  Widget build(BuildContext context) {
    final borderColor = ShadcnColors.borderOf(context);
    final effectiveMargin = margin ?? const EdgeInsets.symmetric(vertical: AppSpacing.md);
    final effectiveThickness = thickness ?? 1;

    if (orientedVertical) {
      return Container(
        margin: effectiveMargin,
        width: effectiveThickness,
        height: double.infinity,
        color: borderColor,
      );
    }

    if (text != null) {
      return Row(
        children: [
          Expanded(
            child: Divider(
              height: effectiveThickness.toInt().toDouble(),
              thickness: effectiveThickness,
              color: borderColor,
            ),
          ),
          Flexible(
            flex: 6,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              child: Text(
                text!,
                textAlign: TextAlign.center,
                style: textStyle ??
                    Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: ShadcnColors.mutedForegroundOf(context),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
              ),
            ),
          ),
          Expanded(
            child: Divider(
              height: effectiveThickness.toInt().toDouble(),
              thickness: effectiveThickness,
              color: borderColor,
            ),
          ),
        ],
      );
    }

    return Divider(
      height: effectiveThickness.toInt().toDouble(),
      thickness: effectiveThickness,
      color: borderColor,
    );
  }
}

/// A shadcn-inspired horizontal divider with optional centered label.
class ShadcnDivider extends StatelessWidget {
  final String? label;

  const ShadcnDivider({super.key, this.label});

  @override
  Widget build(BuildContext context) {
    return ShadcnSeparator(text: label);
  }
}
