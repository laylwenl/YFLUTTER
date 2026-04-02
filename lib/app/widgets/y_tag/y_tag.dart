import 'package:flutter/material.dart';
import '../../core/styles/y_design_tokens.dart';

enum YTagSize { small, medium, large }

/// Y-Design 标签组件
/// 参考 Ant Design / TDesign 规范
class YTag extends StatelessWidget {
  const YTag(
    this.text, {
    super.key,
    this.type = YAlertType.info,
    this.size = YTagSize.medium,
    this.isOutline = false,
  });

  final String text;
  final YAlertType type;
  final YTagSize size;
  final bool isOutline;

  @override
  Widget build(BuildContext context) {
    Color color = YDesignTokens.primary;
    Color bgColor = YDesignTokens.primaryLight;

    switch (type) {
      case YAlertType.info:
        color = YDesignTokens.primary;
        bgColor = YDesignTokens.primaryLight;
        break;
      case YAlertType.success:
        color = YDesignTokens.success;
        bgColor = YDesignTokens.successLight;
        break;
      case YAlertType.warning:
        color = YDesignTokens.warning;
        bgColor = YDesignTokens.warningLight;
        break;
      case YAlertType.error:
        color = YDesignTokens.error;
        bgColor = YDesignTokens.errorLight;
        break;
    }

    double vPadding = size == YTagSize.small ? 2 : (size == YTagSize.large ? 6 : 4);
    double hPadding = size == YTagSize.small ? 4 : (size == YTagSize.large ? 10 : 8);
    double fontSize = size == YTagSize.small ? 10 : 12;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: hPadding, vertical: vPadding),
      decoration: BoxDecoration(
        color: isOutline ? Colors.transparent : bgColor,
        borderRadius: BorderRadius.circular(YDesignTokens.radiusXS),
        border: Border.all(color: color.withOpacity(0.5), width: 0.5),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

/// Y-Design 徽标组件
/// 参考 TDesign / Ant Design 规范
class YBadge extends StatelessWidget {
  const YBadge({
    super.key,
    this.count,
    this.dot = false,
    this.child,
    this.overflowCount = 99,
  });

  final int? count;
  final bool dot;
  final Widget? child;
  final int overflowCount;

  @override
  Widget build(BuildContext context) {
    if (child == null) return _buildBadge();

    return Stack(
      clipBehavior: Clip.none,
      children: [
        child!,
        Positioned(
          top: -4,
          right: -8,
          child: _buildBadge(),
        ),
      ],
    );
  }

  Widget _buildBadge() {
    if (dot) {
      return Container(
        width: 8,
        height: 8,
        decoration: const BoxDecoration(color: YDesignTokens.error, shape: BoxShape.circle),
      );
    }

    if (count == null || count == 0) return const SizedBox.shrink();

    final text = count! > overflowCount ? '$overflowCount+' : '$count';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
      constraints: const BoxConstraints(minWidth: 16),
      decoration: BoxDecoration(
        color: YDesignTokens.error,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white, width: 1),
      ),
      child: Center(
        child: Text(
          text,
          style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
