import 'package:flutter/material.dart';

import '../../core/styles/y_design_tokens.dart';

/// Y-Design 步进器组件
/// 用于数值精确调整
class YStepper extends StatelessWidget {
  const YStepper({
    required this.value,
    super.key,
    this.onChanged,
    this.min,
    this.max,
    this.step = 1,
    this.isDisabled = false,
  });

  final int value;
  final ValueChanged<int>? onChanged;
  final int? min;
  final int? max;
  final int step;
  final bool isDisabled;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: 100,
      height: 32,
      decoration: BoxDecoration(
        color: isDark ? YDesignTokens.darkCard : YDesignTokens.card,
        border: Border.all(color: isDark ? YDesignTokens.darkDivider : YDesignTokens.divider),
        borderRadius: BorderRadius.circular(YDesignTokens.radiusS),
      ),
      child: Row(
        children: [
          _buildButton(
            context,
            icon: Icons.remove_rounded,
            isDisabled: isDisabled || (min != null && value <= min!),
            onTap: () => _handleValueChange(value - step),
          ),
          Expanded(
            child: Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                border: Border.symmetric(
                    vertical: BorderSide(
                        color: isDark ? YDesignTokens.darkDivider : YDesignTokens.divider,
                        width: 0.5)),
              ),
              child: Text(
                value.toString(),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: isDisabled
                      ? YDesignTokens.textDisabled
                      : (isDark ? YDesignTokens.darkTextBody : YDesignTokens.textBody),
                ),
              ),
            ),
          ),
          _buildButton(
            context,
            icon: Icons.add_rounded,
            isDisabled: isDisabled || (max != null && value >= max!),
            onTap: () => _handleValueChange(value + step),
          ),
        ],
      ),
    );
  }

  void _handleValueChange(int newValue) {
    if (min != null && newValue < min!) newValue = min!;
    if (max != null && newValue > max!) newValue = max!;
    onChanged?.call(newValue);
  }

  Widget _buildButton(BuildContext context,
      {required IconData icon, required bool isDisabled, required VoidCallback onTap}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return InkWell(
      onTap: isDisabled ? null : onTap,
      borderRadius: BorderRadius.circular(YDesignTokens.radiusS),
      child: Container(
        width: 30,
        alignment: Alignment.center,
        child: Icon(
          icon,
          size: 16,
          color: isDisabled
              ? YDesignTokens.textDisabled
              : (isDark ? YDesignTokens.darkTextBody : YDesignTokens.textBody),
        ),
      ),
    );
  }
}
