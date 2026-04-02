import 'package:flutter/material.dart';
import '../../core/styles/y_design_tokens.dart';

/// Y-Design 统一搜索框组件
/// 参考 TDesign / Bruno 规范，支持沉浸式与多种动作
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
                  prefixIcon: const Icon(Icons.search_rounded, size: 18, color: YDesignTokens.textPlaceholder),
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

/// Y-Design 滑块组件
/// 参考 Ant Design 规范，用于数值选择
class YSlider extends StatelessWidget {
  const YSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 100,
    this.isDisabled = false,
  });

  final double value;
  final ValueChanged<double>? onChanged;
  final double min;
  final double max;
  final bool isDisabled;

  @override
  Widget build(BuildContext context) {
    return SliderTheme(
      data: SliderThemeData(
        activeTrackColor: YDesignTokens.primary,
        inactiveTrackColor: YDesignTokens.textDisabled,
        thumbColor: Colors.white,
        overlayColor: YDesignTokens.primary.withOpacity(0.1),
        trackHeight: 4,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8, elevation: 2),
      ),
      child: Slider(
        value: value,
        onChanged: isDisabled ? null : onChanged,
        min: min,
        max: max,
      ),
    );
  }
}
