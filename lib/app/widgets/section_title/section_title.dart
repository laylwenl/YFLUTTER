import 'package:flutter/material.dart';

/// 卡片标题组件
class SectionTitle extends StatelessWidget {
  final String title;
  final double? fontSize;
  final Color? textColor;
  final double? underlineWidth;
  final double? underlineHeight;
  final double? marginBottom;
  final Alignment? alignment;
  final Color? gradientStartColor;
  final Color? gradientEndColor;
  final Widget? trailing; // 右侧插槽

  const SectionTitle({
    super.key,
    required this.title,
    this.fontSize,
    this.textColor,
    this.underlineWidth,
    this.underlineHeight,
    this.marginBottom,
    this.alignment,
    this.gradientStartColor,
    this.gradientEndColor,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: marginBottom ?? 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // 左侧标题
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: fontSize ?? 16,
                  fontWeight: FontWeight.w600,
                  color: textColor ?? const Color(0xFF323233),
                ),
              ),
              const SizedBox(height: 3),
              Container(
                width: underlineWidth ?? 40,
                height: underlineHeight ?? 4,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      gradientStartColor ?? const Color(0xFF004DF3),
                      gradientEndColor ?? const Color(0xFFD2DAEB),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ],
          ),
          // 右侧插槽
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}
