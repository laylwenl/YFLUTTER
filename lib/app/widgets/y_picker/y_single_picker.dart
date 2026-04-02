import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../core/styles/y_design_tokens.dart';

/// Y-Design 统一选择器组件
/// 由底部弹窗 + CupertinoPicker 构成
class YPicker {
  YPicker._();

  /// 显示单列选择器
  static Future<void> show(
    BuildContext context, {
    required List<String> options,
    required ValueChanged<int> onConfirm,
    String? title,
    int initialIndex = 0,
  }) {
    int selectedIndex = initialIndex;

    return showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        final isDark = Theme.of(context).brightness == Brightness.dark;

        return Container(
          height: 300,
          decoration: BoxDecoration(
            color: isDark ? YDesignTokens.darkCard : YDesignTokens.card,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(YDesignTokens.radiusL)),
          ),
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: const Text('取消',
                          style: TextStyle(color: YDesignTokens.textSecondary, fontSize: 16)),
                    ),
                    if (title != null)
                      Text(title,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                    GestureDetector(
                      onTap: () {
                        onConfirm(selectedIndex);
                        Navigator.of(context).pop();
                      },
                      child: const Text('确定',
                          style: TextStyle(
                              color: YDesignTokens.primary,
                              fontSize: 16,
                              fontWeight: FontWeight.w600)),
                    ),
                  ],
                ),
              ),
              const Divider(height: 0.5, thickness: 0.5, color: YDesignTokens.divider),
              // Picker
              Expanded(
                child: CupertinoPicker(
                  itemExtent: 44,
                  scrollController: FixedExtentScrollController(initialItem: initialIndex),
                  onSelectedItemChanged: (index) => selectedIndex = index,
                  children: options
                      .map((opt) => Center(
                          child: Text(opt,
                              style: TextStyle(
                                  fontSize: 18,
                                  color: isDark
                                      ? YDesignTokens.darkTextBody
                                      : YDesignTokens.textBody))))
                      .toList(),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Y-Design 日期选择器
class YDatePicker {
  YDatePicker._();

  static Future<void> show(
    BuildContext context, {
    required ValueChanged<DateTime> onConfirm,
    DateTime? initialDate,
    DateTime? firstDate,
    DateTime? lastDate,
  }) {
    DateTime selectedDate = initialDate ?? DateTime.now();

    return showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        final isDark = Theme.of(context).brightness == Brightness.dark;

        return Container(
          height: 300,
          decoration: BoxDecoration(
            color: isDark ? YDesignTokens.darkCard : YDesignTokens.card,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(YDesignTokens.radiusL)),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: const Text('取消',
                          style: TextStyle(color: YDesignTokens.textSecondary, fontSize: 16)),
                    ),
                    const Text('选择日期', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                    GestureDetector(
                      onTap: () {
                        onConfirm(selectedDate);
                        Navigator.of(context).pop();
                      },
                      child: const Text('确定',
                          style: TextStyle(
                              color: YDesignTokens.primary,
                              fontSize: 16,
                              fontWeight: FontWeight.w600)),
                    ),
                  ],
                ),
              ),
              const Divider(height: 0.5, thickness: 0.5, color: YDesignTokens.divider),
              Expanded(
                child: CupertinoDatePicker(
                  mode: CupertinoDatePickerMode.date,
                  initialDateTime: selectedDate,
                  minimumDate: firstDate,
                  maximumDate: lastDate,
                  onDateTimeChanged: (date) => selectedDate = date,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
