import 'package:bruno/bruno.dart';
import 'package:flutter/material.dart';

/// 公共空状态组件
/// 用于展示无数据、加载失败等异常状态
class CommonEmptyState extends StatelessWidget {

  const CommonEmptyState({
    super.key,
    this.title,
    this.buttonText,
    this.onRetry,
    this.imagePath,
    this.isCenterVertical = true,
  });

  /// 无数据状态
  factory CommonEmptyState.noData({
    String? title,
    String? buttonText,
    VoidCallback? onRetry,
  }) {
    return CommonEmptyState(
      title: title ?? '暂无数据',
      buttonText: buttonText,
      onRetry: onRetry,
      imagePath: null,
    );
  }

  /// 加载失败状态
  factory CommonEmptyState.error({
    String? title,
    String? buttonText,
    VoidCallback? onRetry,
  }) {
    return CommonEmptyState(
      title: title ?? '获取数据失败，请重试',
      buttonText: buttonText ?? '请点击页面重试',
      onRetry: onRetry,
      imagePath: null,
    );
  }
  final String? title;
  final String? buttonText;
  final VoidCallback? onRetry;
  final String? imagePath;
  final bool isCenterVertical;

  @override
  Widget build(BuildContext context) {
    // 如果没有按钮，不设置 operateTexts 和 operateAreaType
    if (buttonText == null) {
      return BrnAbnormalStateWidget(
        img: imagePath != null ? Image.asset(imagePath!, scale: 3.0) : null,
        isCenterVertical: isCenterVertical,
        title: title ?? '暂无数据',
      );
    }

    // 有按钮时设置完整参数
    return BrnAbnormalStateWidget(
      img: imagePath != null ? Image.asset(imagePath!, scale: 3.0) : null,
      isCenterVertical: isCenterVertical,
      title: title ?? '暂无数据',
      operateTexts: <String>[buttonText!],
      operateAreaType: OperateAreaType.textButton,
      action: onRetry != null
          ? (index) {
              onRetry?.call();
            }
          : null,
    );
  }
}
