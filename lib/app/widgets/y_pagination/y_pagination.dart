import 'package:flutter/material.dart';
import '../../core/styles/y_design_tokens.dart';

/// Y-Design 分页组件
/// 参考 Ant Design 规范，用于加载更多数据
class YPagination extends StatelessWidget {
  const YPagination({
    super.key,
    required this.current,
    required this.total,
    this.pageSize = 10,
    this.onChanged,
  });

  /// 当前页码 (1-indexed)
  final int current;

  /// 数据总数
  final int total;

  /// 每页条数
  final int pageSize;

  /// 页码改变的回调
  final ValueChanged<int>? onChanged;

  @override
  Widget build(BuildContext context) {
    final pageCount = (total / pageSize).ceil();
    if (pageCount <= 1) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildPageItem(
          context,
          icon: Icons.chevron_left_rounded,
          isDisabled: current <= 1,
          onTap: () => onChanged?.call(current - 1),
        ),
        const SizedBox(width: 8),
        Text(
          '$current / $pageCount',
          style: TextStyle(
            fontSize: 14,
            color: isDark ? YDesignTokens.darkTextBody : YDesignTokens.textBody,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(width: 8),
        _buildPageItem(
          context,
          icon: Icons.chevron_right_rounded,
          isDisabled: current >= pageCount,
          onTap: () => onChanged?.call(current + 1),
        ),
      ],
    );
  }

  Widget _buildPageItem(
    BuildContext context, {
    required IconData icon,
    required bool isDisabled,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = isDisabled
        ? YDesignTokens.textDisabled
        : (isDark ? YDesignTokens.darkTextBody : YDesignTokens.textBody);

    return InkWell(
      onTap: isDisabled ? null : onTap,
      borderRadius: BorderRadius.circular(YDesignTokens.radiusS),
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          border: Border.all(color: isDark ? YDesignTokens.darkDivider : YDesignTokens.divider),
          borderRadius: BorderRadius.circular(YDesignTokens.radiusS),
        ),
        child: Icon(icon, size: 18, color: color),
      ),
    );
  }
}

