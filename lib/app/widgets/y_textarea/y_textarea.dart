import 'package:flutter/material.dart';

import '../../core/styles/y_design_tokens.dart';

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
