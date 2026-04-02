import 'package:flutter/material.dart';

import '../../core/styles/y_design_tokens.dart';

/// Y-Design 开关组件
class YSwitch extends StatelessWidget {
  const YSwitch({
    required this.value,
    super.key,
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
      activeThumbColor: YDesignTokens.primary,
      activeTrackColor: YDesignTokens.primary.withValues(alpha: 0.5),
      inactiveThumbColor: Colors.white,
      inactiveTrackColor: YDesignTokens.textDisabled,
    );
  }
}
