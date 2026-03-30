import 'package:flutter/material.dart';
import '../../../../../core/constants/app_constants.dart';
import '../../../../../data/models/exam_model.dart';

/// 通知列表项
class NoticeListItem extends StatelessWidget {

  const NoticeListItem({required this.notice, required this.onTap, super.key});
  final NoticeAnnouncement notice;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // 判断是否有有效的封面图
    final hasValidImage =
        notice.coverImage != null && notice.coverImage!.isNotEmpty;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppConstants.spacingMedium),
        decoration: const BoxDecoration(
          border: Border(
            bottom: BorderSide(color: Color(0xFFEEEEEE), width: 1),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 左侧内容
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 标题
                  Text(
                    notice.title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF333333),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: AppConstants.spacingSmall),

                  // 阅读数和时间
                  Row(
                    children: [
                      Text(
                        '阅读 ${notice.readCount ?? 0}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF999999),
                        ),
                      ),
                      const SizedBox(width: AppConstants.spacingMedium),
                      Text(
                        notice.publishTime ?? notice.publishDate ?? '',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF999999),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // 右侧缩略图（只在有有效图片时显示）
            if (hasValidImage) ...[
              const SizedBox(width: AppConstants.spacingMedium),
              ClipRRect(
                borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
                child: Image.network(
                  notice.coverImage!,
                  width: 80,
                  height: 60,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    // 图片加载失败时返回空容器（不显示）
                    return const SizedBox.shrink();
                  },
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    // 加载中显示占位符
                    return Container(
                      width: 80,
                      height: 60,
                      color: const Color(0xFFF5F5F5),
                      child: const Center(
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Color(0xFF3C9CFF),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
