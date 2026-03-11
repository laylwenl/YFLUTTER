import 'package:flutter/material.dart';
import '../../../../../core/constants/app_constants.dart';

/// 考试通知横幅
class ExamNoticeBanner extends StatelessWidget {
  final int count;
  final VoidCallback onTap;

  const ExamNoticeBanner({super.key, required this.count, required this.onTap});

  @override
  Widget build(BuildContext context) {
    if (count == 0) {
      return const SizedBox.shrink();
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.only(bottom: AppConstants.spacingMedium),
        padding: EdgeInsets.symmetric(
          horizontal: AppConstants.spacingLarge,
          vertical: AppConstants.spacingMedium,
        ),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF7E6),
          borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
        ),
        child: Row(
          children: [
            // 喇叭图标
            Icon(Icons.volume_up, color: Color(0xFFFF9800), size: 20),
            SizedBox(width: AppConstants.spacingSmall),

            // 文本
            Expanded(
              child: Text(
                '您有 $count 条新的考试需要处理',
                style: TextStyle(fontSize: 14, color: Color(0xFFFF9800)),
              ),
            ),

            // 立即考试按钮
            Row(
              children: [
                Text(
                  '立即考试',
                  style: TextStyle(
                    fontSize: 14,
                    color: Color(0xFF3C9CFF),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Icon(Icons.chevron_right, size: 18, color: Color(0xFF3C9CFF)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
