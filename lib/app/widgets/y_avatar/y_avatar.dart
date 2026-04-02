import 'package:flutter/material.dart';
import '../../core/styles/y_design_tokens.dart';

enum YAvatarShape { circle, square }

/// Y-Design 头像组件
/// 参考 TDesign / Ant Design 规范，支持多种形状与规格
class YAvatar extends StatelessWidget {
  const YAvatar({
    super.key,
    this.url,
    this.text,
    this.icon,
    this.size = 40.0,
    this.shape = YAvatarShape.circle,
  });

  final String? url;
  final String? text;
  final IconData? icon;
  final double size;
  final YAvatarShape shape;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    Widget content;
    if (url != null) {
      content = Image.network(url!, fit: BoxFit.cover, errorBuilder: (context, error, stackTrace) => _buildPlaceholder(isDark));
    } else if (text != null) {
      content = Container(
        alignment: Alignment.center,
        color: YDesignTokens.primary,
        child: Text(
          text!.substring(0, 1).toUpperCase(),
          style: TextStyle(color: Colors.white, fontSize: size * 0.4, fontWeight: FontWeight.w600),
        ),
      );
    } else if (icon != null) {
      content = Container(
        alignment: Alignment.center,
        color: isDark ? YDesignTokens.darkDivider : YDesignTokens.divider,
        child: Icon(icon, size: size * 0.5, color: isDark ? YDesignTokens.darkTextSecondary : YDesignTokens.textSecondary),
      );
    } else {
      content = _buildPlaceholder(isDark);
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: isDark ? YDesignTokens.darkDivider : YDesignTokens.divider,
        borderRadius: shape == YAvatarShape.circle ? BorderRadius.circular(size / 2) : BorderRadius.circular(YDesignTokens.radiusS),
      ),
      clipBehavior: Clip.antiAlias,
      child: content,
    );
  }

  Widget _buildPlaceholder(bool isDark) {
    return Container(
      alignment: Alignment.center,
      color: isDark ? YDesignTokens.darkDivider : YDesignTokens.divider,
      child: Icon(Icons.person_rounded, size: size * 0.6, color: isDark ? YDesignTokens.darkTextSecondary : YDesignTokens.textSecondary),
    );
  }
}

/// Y-Design 空状态组件
/// 参考 TDesign / Bruno 规范，用于展示无数据或错误后的占位图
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
            image ?? Icon(Icons.auto_awesome_mosaic_rounded, size: 80, color: (isDark ? YDesignTokens.darkDivider : YDesignTokens.divider).withOpacity(0.5)),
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
