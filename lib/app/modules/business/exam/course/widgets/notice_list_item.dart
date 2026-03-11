import 'package:flutter/material.dart';
import '../../../../../core/constants/app_constants.dart';
import '../../../../../data/models/exam_model.dart';

/// 通知列表项
class NoticeListItem extends StatelessWidget {
  final NoticeAnnouncement notice;
  final VoidCallback onTap;

  const NoticeListItem({super.key, required this.notice, required this.onTap});

  @override
  Widget build(BuildContext context) {
    // 判断是否有有效的封面图
    final hasValidImage =
        notice.coverImage != null && notice.coverImage!.isNotEmpty;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(AppConstants.spacingMedium),
        decoration: BoxDecoration(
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
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF333333),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: AppConstants.spacingSmall),

                  // 阅读数和时间
                  Row(
                    children: [
                      Text(
                        '阅读 ${notice.readCount ?? 0}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF999999),
                        ),
                      ),
                      SizedBox(width: AppConstants.spacingMedium),
                      Text(
                        notice.publishTime ?? notice.publishDate ?? '',
                        style: TextStyle(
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
              SizedBox(width: AppConstants.spacingMedium),
              ClipRRect(
                borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
                child: Image.network(
                  notice.coverImage!,
                  width: 80,
                  height: 60,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    // 图片加载失败时返回空容器（不显示）
                    return SizedBox.shrink();
                  },
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    // 加载中显示占位符
                    return Container(
                      width: 80,
                      height: 60,
                      color: Color(0xFFF5F5F5),
                      child: Center(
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
