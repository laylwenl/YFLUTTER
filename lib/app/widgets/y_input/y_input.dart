import 'package:flutter/material.dart';
import '../../core/styles/y_design_tokens.dart';

/// Y-Design 统一输入框组件
/// 参考 Ant Design / TDesign 规范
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
    this.keyboardType = TextInputType.text,
    this.obscureText = false,
    this.readOnly = false,
    this.showClear = true,
    this.maxLength,
    this.showCount = false,
  });

  final TextEditingController? controller;
  final String? placeholder;
  final String? label;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextInputType keyboardType;
  final bool obscureText;
  final bool readOnly;
  final bool showClear;
  final int? maxLength;
  final bool showCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) ...[
          Text(
            label!,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: isDark ? YDesignTokens.darkTextBody : YDesignTokens.textBody,
            ),
          ),
          const SizedBox(height: 8),
        ],
        TextField(
          controller: controller,
          onChanged: onChanged,
          onSubmitted: onSubmitted,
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
            suffixIcon: suffixIcon ?? (showClear && controller != null ? IconButton(
              icon: const Icon(Icons.cancel_rounded, size: 18, color: YDesignTokens.textPlaceholder),
              onPressed: () {
                controller?.clear();
                onChanged?.call('');
              },
            ) : null),
            counterText: showCount ? null : '',
            filled: true,
            fillColor: isDark ? YDesignTokens.darkCard : YDesignTokens.card,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: YDesignTokens.spacingM,
              vertical: YDesignTokens.spacingM,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(YDesignTokens.radiusM),
              borderSide: BorderSide(color: isDark ? YDesignTokens.darkDivider : YDesignTokens.divider),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(YDesignTokens.radiusM),
              borderSide: const BorderSide(color: YDesignTokens.primary, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}

/// Y-Design 文本域组件
class YTextarea extends StatelessWidget {
  const YTextarea({
    super.key,
    this.controller,
    this.placeholder,
    this.maxLines = 4,
    this.minLines = 2,
    this.maxLength,
    this.showCount = true,
  });

  final TextEditingController? controller;
  final String? placeholder;
  final int maxLines;
  final int minLines;
  final int? maxLength;
  final bool showCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return TextField(
      controller: controller,
      maxLines: maxLines,
      minLines: minLines,
      maxLength: maxLength,
      style: TextStyle(
        fontSize: 16,
        color: isDark ? YDesignTokens.darkTextBody : YDesignTokens.textBody,
      ),
      decoration: InputDecoration(
        hintText: placeholder,
        hintStyle: const TextStyle(color: YDesignTokens.textPlaceholder, fontSize: 16),
        counterText: showCount ? null : '',
        filled: true,
        fillColor: isDark ? YDesignTokens.darkCard : YDesignTokens.card,
        contentPadding: const EdgeInsets.all(YDesignTokens.spacingM),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(YDesignTokens.radiusM),
          borderSide: BorderSide(color: isDark ? YDesignTokens.darkDivider : YDesignTokens.divider),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(YDesignTokens.radiusM),
          borderSide: const BorderSide(color: YDesignTokens.primary, width: 1.5),
        ),
      ),
    );
  }
}
