import 'package:flutter/material.dart';

import '../../core/styles/y_design_tokens.dart';

/// Y-Design 统一输入框组件
class YInput extends StatelessWidget {
  const YInput({
    super.key,
    this.controller,
    this.placeholder,
    this.label,
    this.prefixIcon,
    this.suffixIcon,
    this.onChanged,
    this.onSubmitted,
    this.validator,
    this.keyboardType = TextInputType.text,
    this.obscureText = false,
    this.readOnly = false,
    this.showClear = true,
    this.maxLength,
    this.showCount = false,
    this.errorText,
    this.isRequired = false,
  });

  final TextEditingController? controller;
  final String? placeholder;
  final String? label;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final FormFieldValidator<String>? validator;
  final TextInputType keyboardType;
  final bool obscureText;
  final bool readOnly;
  final bool showClear;
  final int? maxLength;
  final bool showCount;
  final String? errorText;
  final bool isRequired;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) ...[
          Row(
            children: [
              Text(
                label!,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: isDark ? YDesignTokens.darkTextBody : YDesignTokens.textBody,
                ),
              ),
              if (isRequired)
                const Text(' *', style: TextStyle(color: YDesignTokens.error, fontSize: 14)),
            ],
          ),
          const SizedBox(height: 8),
        ],
        TextFormField(
          controller: controller,
          onChanged: onChanged,
          onFieldSubmitted: onSubmitted,
          validator: validator,
          keyboardType: keyboardType,
          obscureText: obscureText,
          readOnly: readOnly,
          maxLength: maxLength,
          style: TextStyle(
            fontSize: 16,
            color: isDark ? YDesignTokens.darkTextBody : YDesignTokens.textBody,
          ),
          decoration: InputDecoration(
            hintText: placeholder,
            hintStyle: const TextStyle(color: YDesignTokens.textPlaceholder, fontSize: 16),
            prefixIcon: prefixIcon,
            suffixIcon: suffixIcon ??
                (showClear && controller != null
                    ? IconButton(
                        icon: const Icon(Icons.cancel_rounded,
                            size: 18, color: YDesignTokens.textPlaceholder),
                        onPressed: () {
                          controller?.clear();
                          onChanged?.call('');
                        },
                      )
                    : null),
            errorText: errorText,
            counterText: showCount ? null : '',
            filled: true,
            fillColor: isDark ? YDesignTokens.darkCard : YDesignTokens.card,
            contentPadding: const EdgeInsets.all(YDesignTokens.spacingM),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(YDesignTokens.radiusM),
              borderSide:
                  BorderSide(color: isDark ? YDesignTokens.darkDivider : YDesignTokens.divider),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(YDesignTokens.radiusM),
              borderSide: const BorderSide(color: YDesignTokens.primary, width: 1.5),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(YDesignTokens.radiusM),
              borderSide: const BorderSide(color: YDesignTokens.error, width: 1),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(YDesignTokens.radiusM),
              borderSide: const BorderSide(color: YDesignTokens.error, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}
