import 'package:flutter/material.dart';

import '../../core/styles/y_design_tokens.dart';

/// Y-Design 区块标题组件
class YSectionTitle extends StatelessWidget {
  const YSectionTitle({
    super.key,
    required this.title,
    this.subTitle,
    this.extra,
    this.showMarker = true,
  });

  final String title;
  final String? subTitle;
  final Widget? extra;
  final bool showMarker;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: YDesignTokens.spacingM,
        vertical: YDesignTokens.spacingM,
      ),
      child: Row(
        children: [
          if (showMarker) ...[
            Container(
              width: 3,
              height: 16,
              decoration: BoxDecoration(
                color: YDesignTokens.primary,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 8),
          ],
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (subTitle != null) ...[
            const SizedBox(width: 8),
            Text(
              subTitle!,
              style: const TextStyle(
                fontSize: 12,
                color: YDesignTokens.textSecondary,
              ),
            ),
          ],
          const Spacer(),
          if (extra != null) extra!,
        ],
      ),
    );
  }
}
