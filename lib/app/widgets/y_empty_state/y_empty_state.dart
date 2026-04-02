import 'package:flutter/material.dart';

import '../../core/styles/y_design_tokens.dart';

/// Y-Design 空状态组件
/// 用于展示无数据或错误后的占位图
class YEmptyState extends StatelessWidget {
  const YEmptyState({
    super.key,
    this.title = '暂无数据',
    this.description,
    this.image,
    this.action,
  });

  final String title;
  final String? description;
  final Widget? image;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(48),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            image ??
                Icon(Icons.auto_awesome_mosaic_rounded,
                    size: 80,
                    color: (isDark ? YDesignTokens.darkDivider : YDesignTokens.divider)
                        .withValues(alpha: 0.5)),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
            if (description != null) ...[
              const SizedBox(height: 8),
              Text(
                description!,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14, color: YDesignTokens.textSecondary),
              ),
            ],
            if (action != null) ...[
              const SizedBox(height: 24),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}
