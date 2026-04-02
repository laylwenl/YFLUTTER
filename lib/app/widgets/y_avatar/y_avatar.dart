import 'package:flutter/material.dart';

import '../../core/styles/y_design_tokens.dart';

enum YAvatarShape { circle, square }

/// Y-Design 头像组件
/// 支持多种形状与规格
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
      content = Image.network(url!,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => _buildPlaceholder(isDark));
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
        child: Icon(icon,
            size: size * 0.5,
            color: isDark ? YDesignTokens.darkTextSecondary : YDesignTokens.textSecondary),
      );
    } else {
      content = _buildPlaceholder(isDark);
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: isDark ? YDesignTokens.darkDivider : YDesignTokens.divider,
        borderRadius: shape == YAvatarShape.circle
            ? BorderRadius.circular(size / 2)
            : BorderRadius.circular(YDesignTokens.radiusS),
      ),
      clipBehavior: Clip.antiAlias,
      child: content,
    );
  }

  Widget _buildPlaceholder(bool isDark) {
    return Container(
      alignment: Alignment.center,
      color: isDark ? YDesignTokens.darkDivider : YDesignTokens.divider,
      child: Icon(Icons.person_rounded,
          size: size * 0.6,
          color: isDark ? YDesignTokens.darkTextSecondary : YDesignTokens.textSecondary),
    );
  }
}
