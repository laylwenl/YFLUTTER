import 'package:flutter/material.dart';
import '../../core/styles/y_design_tokens.dart';

/// Y-Design 步骤条组件
/// 参考 TDesign / Ant Design 规范，用于展示复杂流程的任务进度
class YSteps extends StatelessWidget {
  const YSteps({
    super.key,
    required this.current,
    required this.steps,
    this.direction = Axis.horizontal,
  });

  /// 当前进度 (0-indexed)
  final int current;

  /// 步骤项列表
  final List<YStepItem> steps;

  /// 排列方向
  final Axis direction;

  @override
  Widget build(BuildContext context) {
    if (direction == Axis.horizontal) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(steps.length, (index) {
          final isLast = index == steps.length - 1;
          return Expanded(
            flex: isLast ? 0 : 1,
            child: _buildStepItem(context, index, isLast),
          );
        }),
      );
    } else {
      return Column(
        children: List.generate(steps.length, (index) {
          return _buildStepItem(context, index, index == steps.length - 1);
        }),
      );
    }
  }

  Widget _buildStepItem(BuildContext context, int index, bool isLast) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isComplete = index < current;
    final isCurrent = index == current;
    
    Color dotColor = isComplete || isCurrent ? YDesignTokens.primary : (isDark ? YDesignTokens.darkDivider : YDesignTokens.divider);
    Color textColor = isComplete || isCurrent ? (isDark ? YDesignTokens.darkTextBody : YDesignTokens.textBody) : YDesignTokens.textSecondary;

    Widget dot = Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: isCurrent ? YDesignTokens.primary : Colors.transparent,
        border: Border.all(color: dotColor, width: 1.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
        child: isComplete
            ? const Icon(Icons.check_rounded, size: 14, color: YDesignTokens.primary)
            : Text(
                '${index + 1}',
                style: TextStyle(
                  fontSize: 12,
                  color: isCurrent ? Colors.white : dotColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
      ),
    );

    if (direction == Axis.horizontal) {
      return Row(
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              dot,
              const SizedBox(height: 8),
              Text(
                steps[index].title,
                style: TextStyle(fontSize: 12, color: textColor, fontWeight: isCurrent ? FontWeight.w600 : FontWeight.normal),
              ),
            ],
          ),
          if (!isLast)
            Expanded(
              child: Container(
                height: 1.5,
                margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                color: isComplete ? YDesignTokens.primary : (isDark ? YDesignTokens.darkDivider : YDesignTokens.divider),
              ),
            ),
        ],
      );
    } else {
      // 纵向步骤条
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              dot,
              if (!isLast)
                Container(
                  width: 1.5,
                  height: 48,
                  color: isComplete ? YDesignTokens.primary : (isDark ? YDesignTokens.darkDivider : YDesignTokens.divider),
                ),
            ],
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 2),
              Text(
                steps[index].title,
                style: TextStyle(fontSize: 14, color: textColor, fontWeight: isCurrent ? FontWeight.w600 : FontWeight.normal),
              ),
              if (steps[index].description != null) ...[
                const SizedBox(height: 4),
                Text(
                  steps[index].description!,
                  style: const TextStyle(fontSize: 12, color: YDesignTokens.textSecondary),
                ),
              ],
              const SizedBox(height: 24),
            ],
          ),
        ],
      );
    }
  }
}

class YStepItem {
  const YStepItem({required this.title, this.description});
  final String title;
  final String? description;
}

/// Y-Design 面包屑组件
/// 参考 Ant Design 规范，用于展示当前页面在系统层级结构中的位置
class YBreadcrumb extends StatelessWidget {
  const YBreadcrumb({
    super.key,
    required this.items,
    this.separator = const Icon(Icons.chevron_right_rounded, size: 16, color: YDesignTokens.textPlaceholder),
  });

  final List<YBreadcrumbItem> items;
  final Widget separator;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(items.length, (index) {
          final isLast = index == items.length - 1;
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              GestureDetector(
                onTap: items[index].onTap,
                child: Text(
                  items[index].title,
                  style: TextStyle(
                    fontSize: 14,
                    color: isLast ? YDesignTokens.textBody : YDesignTokens.textSecondary,
                    fontWeight: isLast ? FontWeight.w500 : FontWeight.normal,
                  ),
                ),
              ),
              if (!isLast) Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: separator),
            ],
          );
        }),
      ),
    );
  }
}

class YBreadcrumbItem {
  const YBreadcrumbItem({required this.title, this.onTap});
  final String title;
  final VoidCallback? onTap;
}
