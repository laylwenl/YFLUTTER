import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';

/// 通用卡片组件
/// 结构：
/// - Title 部分：渐变背景，图标 + 标题 + 右侧插槽
/// - 中间部分：白色背景 + padding，内部是浅蓝色背景 + 圆角的内容区域
/// - 底部部分：白色背景，可选（有则显示，没有则不显示）
class CommonCard extends StatelessWidget {
  /// 标题
  final String title;

  /// 图标路径，默认为供应商图标
  final String? icon;

  /// 图标颜色
  final Color iconColor;

  /// 图标大小
  final double iconSize;

  /// 点击事件
  final VoidCallback? onTap;

  /// 右侧插槽内容
  final Widget? headerRight;

  /// 中间内容（浅蓝色背景区域）
  final Widget? content;

  /// 底部内容（白色背景区域）
  final Widget? footer;

  const CommonCard({
    super.key,
    required this.title,
    this.icon,
    this.iconColor = const Color(0xFF333333),
    this.iconSize = 26,
    this.onTap,
    this.headerRight,
    this.content,
    this.footer,
  });

  @override
  Widget build(BuildContext context) {
    return _buildCard();
  }

  Widget _buildCard() {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: AppConstants.spacingMedium),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppConstants.spacingMedium),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppConstants.spacingMedium),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title 部分：渐变背景
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppConstants.spacingMedium,
                  vertical: AppConstants.spacingXSmall,
                ),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [const Color(0xFFE1EEFF), Colors.white],
                  ),
                ),
                child: Row(
                  children: [
                    // Icon
                    Container(
                      width: 28,
                      height: 28,
                      margin: const EdgeInsets.only(
                        right: AppConstants.spacingMedium,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE1EEFF),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      alignment: Alignment.center,
                      child: icon != null
                          ? Image.asset(
                              icon!,
                              fit: BoxFit.cover,
                              width: 26,
                              height: 26,
                            )
                          : Icon(
                              Icons.shopping_bag,
                              color: iconColor,
                              size: iconSize,
                            ),
                    ),
                    // Title
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF333333),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    // Header right slot
                    if (headerRight != null) ...[
                      const SizedBox(width: 8),
                      headerRight!,
                    ],
                  ],
                ),
              ),
              // 中间部分：白色背景 + padding，内部是浅蓝色背景 + 圆角的内容区域
              if (content != null)
                Container(
                  padding: const EdgeInsets.all(AppConstants.spacingMedium),
                  color: Colors.white,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(
                      AppConstants.spacingMedium,
                    ),
                    child: Container(
                      decoration: const BoxDecoration(color: Color(0xFFF1F6FF)),
                      padding: const EdgeInsets.all(AppConstants.spacingXSmall),
                      child: content!,
                    ),
                  ),
                ),
              // 底部部分：白色背景，可选
              if (footer != null)
                Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(AppConstants.spacingMedium),
                      bottomRight: Radius.circular(AppConstants.spacingMedium),
                    ),
                  ),
                  child: footer!,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
