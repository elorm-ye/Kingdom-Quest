import 'package:flutter/material.dart';
import '../../core/theme/app_shadcn_colors.dart';
import '../../core/theme/app_spacing.dart';
import 'shadcn_button.dart';
import 'shadcn_separator.dart';

/// shadcn-ui inspired Dialog.
///
/// shadcn dialogs use a bordered surface with a close button (X) in the
/// top-right corner, a title, description, and action buttons aligned right.
class ShadcnDialog extends StatelessWidget {
  final Widget? child;
  final String? title;
  final String? description;
  final List<Widget> actions;
  final bool showCloseButton;
  final VoidCallback? onClose;

  const ShadcnDialog({
    super.key,
    this.child,
    this.title,
    this.description,
    this.actions = const [],
    this.showCloseButton = true,
    this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final cardColor = ShadcnColors.cardOf(context);
    final borderColor = ShadcnColors.borderOf(context);

    return Dialog(
      backgroundColor: cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
        side: BorderSide(color: borderColor, width: 1),
      ),
      elevation: 0,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 500),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with title, description, and close button
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (title != null) ...[
                              Text(
                                title!,
                                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  color: ShadcnColors.foregroundOf(context),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              if (description != null) ...[
                                const SizedBox(height: AppSpacing.xs),
                                Text(
                                  description!,
                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: ShadcnColors.mutedForegroundOf(context),
                                  ),
                                ),
                              ],
                            ] else if (description != null) ...[
                              Text(
                                description!,
                                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                  color: ShadcnColors.foregroundOf(context),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (showCloseButton)
                        IconButton(
                          icon: const Icon(Icons.close, size: 20),
                          onPressed: onClose ?? () => Navigator.of(context).pop(),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          visualDensity: VisualDensity.compact,
                          color: ShadcnColors.mutedForegroundOf(context),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            // Divider between header and content if there's a title
            if (title != null || description != null)
              ShadcnSeparator(
                margin: EdgeInsets.zero,
                thickness: 1,
              ),
            // Content
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: child ?? const SizedBox.shrink(),
            ),
            // Actions
            if (actions.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.md,
                  AppSpacing.lg,
                  AppSpacing.lg,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: actions,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// A shadcn dialog action button (secondary).
class ShadcnDialogAction extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;

  const ShadcnDialogAction({super.key, required this.text, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return ShadcnButton(
      variant: ButtonVariant.outline,
      onPressed: onPressed,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xl,
        vertical: AppSpacing.md,
      ),
      child: Text(text),
    );
  }
}

/// A shadcn dialog primary action button.
class ShadcnDialogPrimary extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;

  const ShadcnDialogPrimary({super.key, required this.text, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return ShadcnButton(
      variant: ButtonVariant.primary,
      onPressed: onPressed,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xl,
        vertical: AppSpacing.md,
      ),
      child: Text(text),
    );
  }
}

/// Shows a shadcn-style confirmation dialog.
Future<bool> showShadcnConfirmDialog({
  required BuildContext context,
  required String title,
  required String description,
  String confirmText = 'Confirm',
  String cancelText = 'Cancel',
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => ShadcnDialog(
      title: title,
      description: description,
      actions: [
        ShadcnDialogAction(
          text: cancelText,
          onPressed: () => Navigator.of(dialogContext).pop(false),
        ),
        const SizedBox(width: AppSpacing.sm),
        ShadcnDialogPrimary(
          text: confirmText,
          onPressed: () => Navigator.of(dialogContext).pop(true),
        ),
      ],
      showCloseButton: true,
    ),
  );
  return result ?? false;
}
