import 'package:flutter/material.dart';

/// 公共空状态组件
/// 
/// 基于 Material 原生实现，用于展示无数据、加载失败等异常状态
class YEmptyState extends StatelessWidget {
  const YEmptyState({
    super.key,
    this.title,
    this.buttonText,
    this.onRetry,
    this.imagePath,
    this.icon,
    this.isCenterVertical = true,
  });

  /// 无数据状态
  factory YEmptyState.noData({
    String? title,
    String? buttonText,
    VoidCallback? onRetry,
  }) {
    return YEmptyState(
      title: title ?? '暂无数据',
      buttonText: buttonText,
      onRetry: onRetry,
      icon: Icons.inbox_outlined,
    );
  }

  /// 加载失败状态
  factory YEmptyState.error({
    String? title,
    String? buttonText,
    VoidCallback? onRetry,
  }) {
    return YEmptyState(
      title: title ?? '获取数据失败，请重试',
      buttonText: buttonText ?? '请点击页面重试',
      onRetry: onRetry,
      icon: Icons.error_outline,
    );
  }

  final String? title;
  final String? buttonText;
  final VoidCallback? onRetry;
  final String? imagePath;
  final IconData? icon;
  final bool isCenterVertical;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    Widget content = Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (imagePath != null)
          Image.asset(imagePath!, scale: 3.0)
        else
          Icon(icon ?? Icons.inbox_outlined, size: 64, color: theme.disabledColor),
        const SizedBox(height: 16),
        Text(
          title ?? '暂无数据',
          style: theme.textTheme.titleMedium?.copyWith(
            color: theme.disabledColor,
          ),
          textAlign: TextAlign.center,
        ),
        if (buttonText != null) ...[
          const SizedBox(height: 24),
          TextButton(
            onPressed: onRetry,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            child: Text(buttonText!),
          ),
        ],
      ],
    );

    if (isCenterVertical) {
      return Center(child: content);
    }
    
    return Padding(
      padding: const EdgeInsets.only(top: 100),
      child: content,
    );
  }
}
