import 'package:flutter/material.dart';

import '../../core/styles/y_design_tokens.dart';

/// Y-Design 统一对话框组件
/// 支持标题、内容、取消/确定操作
class YDialog {
  YDialog._();

  static Future<T?> show<T>(
    BuildContext context, {
    required String title,
    String? content,
    String confirmText = '确定',
    String cancelText = '取消',
    VoidCallback? onConfirm,
    VoidCallback? onCancel,
    bool showCancel = true,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return showDialog<T>(
      context: context,
      builder: (context) {
        return Center(
          child: Container(
            width: 280,
            decoration: BoxDecoration(
              color: isDark ? YDesignTokens.darkCard : YDesignTokens.card,
              borderRadius: BorderRadius.circular(YDesignTokens.radiusL),
              boxShadow: YDesignTokens.shadowMedium,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 12),
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                ),
                if (content != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                    child: Text(
                      content,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 14, color: YDesignTokens.textSecondary),
                    ),
                  ),
                const SizedBox(height: 12),
                Divider(
                    height: 0.5,
                    thickness: 0.5,
                    color: isDark ? YDesignTokens.darkDivider : YDesignTokens.divider),
                Row(
                  children: [
                    if (showCancel)
                      Expanded(
                        child: TextButton(
                          onPressed: onCancel ?? () => Navigator.pop(context),
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            foregroundColor: YDesignTokens.textSecondary,
                          ),
                          child: Text(cancelText, style: const TextStyle(fontSize: 16)),
                        ),
                      ),
                    if (showCancel)
                      Container(
                          width: 0.5,
                          height: 48,
                          color: isDark ? YDesignTokens.darkDivider : YDesignTokens.divider),
                    Expanded(
                      child: TextButton(
                        onPressed: onConfirm ?? () => Navigator.pop(context),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          foregroundColor: YDesignTokens.primary,
                        ),
                        child: Text(confirmText,
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Y-Design 统一弹出菜单/动作面板组件
class YActionSheet {
  YActionSheet._();

  static Future<void> show(
    BuildContext context, {
    required List<YActionItem> actions,
    String? title,
    String cancelText = '取消',
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: isDark ? YDesignTokens.darkCard : YDesignTokens.card,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(YDesignTokens.radiusL)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (title != null) ...[
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(title,
                    style: const TextStyle(fontSize: 14, color: YDesignTokens.textSecondary)),
              ),
              const Divider(height: 0.5, thickness: 0.5),
            ],
            ...actions.map((action) => InkWell(
                  onTap: () {
                    Navigator.pop(context);
                    action.onTap?.call();
                  },
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    alignment: Alignment.center,
                    child: Text(
                      action.label,
                      style: TextStyle(
                        fontSize: 16,
                        color: action.isDanger
                            ? YDesignTokens.error
                            : (isDark ? YDesignTokens.darkTextBody : YDesignTokens.textBody),
                        fontWeight: action.isBold ? FontWeight.w600 : FontWeight.normal,
                      ),
                    ),
                  ),
                )),
            Container(height: 8, color: isDark ? Colors.black : YDesignTokens.background),
            InkWell(
              onTap: () => Navigator.pop(context),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                alignment: Alignment.center,
                child: Text(cancelText,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class YActionItem {
  const YActionItem({required this.label, this.onTap, this.isDanger = false, this.isBold = false});
  final String label;
  final VoidCallback? onTap;
  final bool isDanger;
  final bool isBold;
}
