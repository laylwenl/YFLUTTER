import 'package:flutter/material.dart';

import '../../core/styles/y_design_tokens.dart';

/// Y-Design 徽标组件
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
