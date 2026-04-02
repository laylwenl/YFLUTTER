import 'package:flutter/material.dart';

import '../../core/styles/y_design_tokens.dart';

/// Y-Design 统一搜索框组件
/// 支持沉浸式与多种动作
class YSearchBar extends StatelessWidget {
  const YSearchBar({
    super.key,
    this.controller,
    this.placeholder = '请输入搜索内容',
    this.onChanged,
    this.onSubmitted,
    this.onCancel,
    this.showCancel = true,
  });

  final TextEditingController? controller;
  final String placeholder;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onCancel;
  final bool showCancel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: YDesignTokens.spacingM, vertical: 8),
      color: isDark ? YDesignTokens.darkCard : YDesignTokens.card,
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 36,
              decoration: BoxDecoration(
                color: isDark ? YDesignTokens.darkBackground : YDesignTokens.background,
                borderRadius: BorderRadius.circular(18),
              ),
              child: TextField(
                controller: controller,
                onChanged: onChanged,
                onSubmitted: onSubmitted,
                decoration: InputDecoration(
                  hintText: placeholder,
                  hintStyle: const TextStyle(fontSize: 14, color: YDesignTokens.textPlaceholder),
                  prefixIcon: const Icon(Icons.search_rounded,
                      size: 18, color: YDesignTokens.textPlaceholder),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 8),
                ),
                style: const TextStyle(fontSize: 14),
              ),
            ),
          ),
          if (showCancel) ...[
            const SizedBox(width: 12),
            GestureDetector(
              onTap: onCancel ?? () => Navigator.of(context).pop(),
              child: const Text(
                '取消',
                style: TextStyle(
                  fontSize: 16,
                  color: YDesignTokens.primary,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
