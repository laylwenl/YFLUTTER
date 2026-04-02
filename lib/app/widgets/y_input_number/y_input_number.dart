import 'package:flutter/material.dart';
import '../../core/styles/y_design_tokens.dart';

/// Y-Design 数字输入组件
/// 参考 Ant Design 规范，用于数值录入
class YInputNumber extends StatelessWidget {
  const YInputNumber({
    super.key,
    required this.value,
    required this.onChanged,
    this.min,
    this.max,
    this.step = 1,
    this.precision = 0,
    this.isDisabled = false,
  });

  final double value;
  final ValueChanged<double>? onChanged;
  final double? min;
  final double? max;
  final double step;
  final int precision;
  final bool isDisabled;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: 120,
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
                border: Border.symmetric(vertical: BorderSide(color: isDark ? YDesignTokens.darkDivider : YDesignTokens.divider, width: 0.5)),
              ),
              child: Text(
                value.toStringAsFixed(precision),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: isDisabled ? YDesignTokens.textDisabled : (isDark ? YDesignTokens.darkTextBody : YDesignTokens.textBody),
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

  void _handleValueChange(double newValue) {
    if (min != null && newValue < min!) newValue = min!;
    if (max != null && newValue > max!) newValue = max!;
    onChanged?.call(newValue);
  }

  Widget _buildButton(BuildContext context, {required IconData icon, required bool isDisabled, required VoidCallback onTap}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return InkWell(
      onTap: isDisabled ? null : onTap,
      borderRadius: BorderRadius.circular(YDesignTokens.radiusS),
      child: Container(
        width: 32,
        alignment: Alignment.center,
        child: Icon(
          icon,
          size: 16,
          color: isDisabled ? YDesignTokens.textDisabled : (isDark ? YDesignTokens.darkTextBody : YDesignTokens.textBody),
        ),
      ),
    );
  }
}

/// Y-Design 开关组件
/// 参考 Ant Design 规范，支持多种规格
class YSwitch extends StatelessWidget {
  const YSwitch({
    super.key,
    required this.value,
    this.onChanged,
    this.isDisabled = false,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final bool isDisabled;

  @override
  Widget build(BuildContext context) {
    return Switch(
      value: value,
      onChanged: isDisabled ? null : onChanged,
      activeColor: Colors.white,
      activeTrackColor: YDesignTokens.primary,
      inactiveThumbColor: Colors.white,
      inactiveTrackColor: YDesignTokens.textDisabled,
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    );
  }
}
