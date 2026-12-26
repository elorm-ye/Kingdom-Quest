import 'package:flutter/material.dart';
import '../../core/theme/app_shadcn_colors.dart';
import '../../core/theme/app_spacing.dart';

/// shadcn-ui inspired form input.
///
/// Pattern: Label above the input field, with optional helper text and
/// error message. Uses border-based design with focus ring.
class ShadcnInput extends StatefulWidget {
  final String? label;
  final String? helperText;
  final String? errorText;
  final String? hintText;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final TextInputType? keyboardType;
  final bool obscureText;
  final IconData? prefixIcon;
  final IconData? suffixIcon;
  final VoidCallback? onSuffixIconPressed;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final FormFieldSetter<String>? onSaved;
  final FormFieldValidator<String>? validator;
  final int? maxLines;
  final int? minLines;
  final bool readOnly;
  final bool enabled;
  final TextCapitalization textCapitalization;
  final EdgeInsetsGeometry? contentPadding;

  const ShadcnInput({
    super.key,
    this.label,
    this.helperText,
    this.errorText,
    this.hintText,
    this.controller,
    this.focusNode,
    this.keyboardType,
    this.obscureText = false,
    this.prefixIcon,
    this.suffixIcon,
    this.onSuffixIconPressed,
    this.onChanged,
    this.onSubmitted,
    this.onSaved,
    this.validator,
    this.maxLines = 1,
    this.minLines,
    this.readOnly = false,
    this.enabled = true,
    this.textCapitalization = TextCapitalization.none,
    this.contentPadding,
  });

  @override
  State<ShadcnInput> createState() => _ShadcnInputState();
}

class _ShadcnInputState extends State<ShadcnInput> {
  bool _obscureText = false;

  @override
  void initState() {
    super.initState();
    _obscureText = widget.obscureText;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hasError = widget.errorText != null && widget.errorText!.isNotEmpty;
    final borderColor = ShadcnColors.borderOf(context);
    final focusColor = ShadcnColors.ringOf(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label != null) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: Row(
              children: [
                Text(
                  widget.label!,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: hasError
                        ? (isDark ? ShadcnColors.destructiveDark : ShadcnColors.destructive)
                        : ShadcnColors.mutedForegroundOf(context),
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(width: 4),
                if (hasError)
                  const Icon(Icons.error_outline, size: 14, color: Colors.red),
              ],
            ),
          ),
        ],
        Focus(
          onFocusChange: (hasFocus) {
            // Focus state handled by visual focus ring below
          },
          child: TextFormField(
            controller: widget.controller,
            focusNode: widget.focusNode,
            keyboardType: widget.keyboardType,
            obscureText: _obscureText,
            onChanged: widget.onChanged,
            onFieldSubmitted: widget.onSubmitted,
            onSaved: widget.onSaved,
            validator: widget.validator,
            maxLines: widget.maxLines,
            minLines: widget.minLines,
            readOnly: widget.readOnly,
            enabled: widget.enabled,
            textCapitalization: widget.textCapitalization,
            style: TextStyle(
              color: ShadcnColors.foregroundOf(context),
              fontSize: 14,
            ),
            decoration: InputDecoration(
              hintText: widget.hintText,
              hintStyle: TextStyle(
                color: ShadcnColors.mutedForegroundOf(context),
                fontSize: 14,
              ),
              filled: true,
              fillColor: ShadcnColors.inputOf(context),
              contentPadding: widget.contentPadding ??
                  const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.md,
                  ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                borderSide: BorderSide(
                  color: hasError
                      ? (isDark ? ShadcnColors.destructiveDark : ShadcnColors.destructive)
                      : borderColor,
                  width: 1,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                borderSide: BorderSide(
                  color: hasError
                      ? (isDark ? ShadcnColors.destructiveDark : ShadcnColors.destructive)
                      : borderColor,
                  width: 1,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                borderSide: BorderSide(
                  color: focusColor,
                  width: 1.5,
                ),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                borderSide: BorderSide(
                  color: isDark ? ShadcnColors.destructiveDark : ShadcnColors.destructive,
                  width: 1,
                ),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                borderSide: BorderSide(
                  color: isDark ? ShadcnColors.destructiveDark : ShadcnColors.destructive,
                  width: 1.5,
                ),
              ),
              disabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                borderSide: BorderSide(
                  color: ShadcnColors.mutedOf(context),
                  width: 1,
                ),
              ),
              prefixIcon: widget.prefixIcon != null
                  ? Icon(
                      widget.prefixIcon,
                      size: 18,
                      color: ShadcnColors.mutedForegroundOf(context),
                    )
                  : null,
              suffixIcon: widget.suffixIcon != null
                  ? IconButton(
                      icon: Icon(
                        widget.suffixIcon,
                        size: 18,
                        color: ShadcnColors.mutedForegroundOf(context),
                      ),
                      onPressed: widget.onSuffixIconPressed,
                      constraints: const BoxConstraints(),
                      padding: EdgeInsets.zero,
                    )
                  : (widget.obscureText
                      ? IconButton(
                          icon: Icon(
                            _obscureText
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            size: 18,
                            color: ShadcnColors.mutedForegroundOf(context),
                          ),
                          onPressed: () =>
                              setState(() => _obscureText = !_obscureText),
                          constraints: const BoxConstraints(),
                          padding: EdgeInsets.zero,
                        )
                      : null),
              errorText: widget.errorText,
              errorStyle: TextStyle(
                color: isDark ? ShadcnColors.destructiveDark : ShadcnColors.destructive,
                fontSize: 12,
              ),
              isDense: true,
            ),
          ),
        ),
        if (widget.helperText != null && !hasError) ...[
          const SizedBox(height: AppSpacing.xs),
          Padding(
            padding: const EdgeInsets.only(left: AppSpacing.xs),
            child: Text(
              widget.helperText!,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: ShadcnColors.mutedForegroundOf(context),
                fontSize: 12,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// A shadcn-inspired text field with label, for use in forms.
class ShadcnFormField extends StatelessWidget {
  final String label;
  final String? helperText;
  final String? errorText;
  final String? hintText;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final TextInputType? keyboardType;
  final bool obscureText;
  final IconData? prefixIcon;
  final IconData? suffixIcon;
  final VoidCallback? onSuffixIconPressed;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final FormFieldSetter<String>? onSaved;
  final FormFieldValidator<String>? validator;
  final int? maxLines;
  final TextCapitalization textCapitalization;
  final bool readOnly;
  final bool enabled;

  const ShadcnFormField({
    super.key,
    required this.label,
    this.helperText,
    this.errorText,
    this.hintText,
    this.controller,
    this.focusNode,
    this.keyboardType,
    this.obscureText = false,
    this.prefixIcon,
    this.suffixIcon,
    this.onSuffixIconPressed,
    this.onChanged,
    this.onSubmitted,
    this.onSaved,
    this.validator,
    this.maxLines = 1,
    this.textCapitalization = TextCapitalization.none,
    this.readOnly = false,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return ShadcnInput(
      label: label,
      helperText: helperText,
      errorText: errorText,
      hintText: hintText,
      controller: controller,
      focusNode: focusNode,
      keyboardType: keyboardType,
      obscureText: obscureText,
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
      onSuffixIconPressed: onSuffixIconPressed,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      onSaved: onSaved,
      validator: validator,
      maxLines: maxLines,
      textCapitalization: textCapitalization,
      readOnly: readOnly,
      enabled: enabled,
    );
  }
}
