import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../../core/constants/app_constants.dart';
import '../../../../../widgets/index.dart';
import '../controllers/notice_detail_controller.dart';

class NoticeDetailView extends GetView<NoticeDetailController> {
  const NoticeDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBar(title: '详情'),
      body: Obx(() {
        if (controller.isLoading.value) {
          return Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF3C9CFF)),
            ),
          );
        }

        final notice = controller.notice.value;
        if (notice == null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.inbox_outlined, size: 64, color: Color(0xFFCCCCCC)),
                SizedBox(height: 16),
                Text(
                  '暂无数据',
                  style: TextStyle(fontSize: 14, color: Color(0xFF999999)),
                ),
              ],
            ),
          );
        }

        final hasImage =
            notice.coverImage != null && notice.coverImage!.isNotEmpty;

        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 封面图
              if (hasImage)
                Obx(() {
                  // 如果图片加载失败，不显示
                  if (controller.imageLoadFailed.value) {
                    return SizedBox.shrink();
                  }

                  return Padding(
                    padding: EdgeInsets.only(
                      top: AppConstants.spacingMedium,
                      left: AppConstants.spacingMedium,
                      right: AppConstants.spacingMedium,
                    ),
                    child: GestureDetector(
                      onTap: () => controller.previewImage(notice.coverImage!),
                      child: AspectRatio(
                        aspectRatio: 16 / 9,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(
                            AppConstants.radiusMedium,
                          ),
                          child: CachedNetworkImage(
                            imageUrl: notice.coverImage!,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            placeholder: (context, url) => Container(
                              color: Color(0xFFF5F5F5),
                              child: Center(
                                child: CircularProgressIndicator(
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Color(0xFF3C9CFF),
                                  ),
                                ),
                              ),
                            ),
                            errorWidget: (context, url, error) {
                              // 延迟标记图片加载失败，避免在build期间修改状态
                              WidgetsBinding.instance.addPostFrameCallback((_) {
                                controller.imageLoadFailed.value = true;
                              });
                              return SizedBox.shrink();
                            },
                          ),
                        ),
                      ),
                    ),
                  );
                }),

              // 内容区域
              Container(
                margin: EdgeInsets.all(AppConstants.spacingMedium),
                padding: EdgeInsets.all(AppConstants.spacingMedium),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(
                    AppConstants.radiusMedium,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 标题
                    Text(
                      notice.title,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF323233),
                        height: 1.5,
                      ),
                    ),

                    SizedBox(height: AppConstants.spacingMedium),

                    Divider(color: Color(0xFFE8E8E8), height: 1),

                    SizedBox(height: AppConstants.spacingMedium),

                    // 富文本内容
                    if (notice.content != null && notice.content!.isNotEmpty)
                      Html(
                        data: notice.content!,
                        style: {
                          "body": Style(
                            fontSize: FontSize(14),
                            lineHeight: LineHeight(1.8),
                            color: Color(0xFF323233),
                            margin: Margins.zero,
                            padding: HtmlPaddings.zero,
                          ),
                          "p": Style(
                            margin: Margins.symmetric(vertical: 8),
                            lineHeight: LineHeight(1.8),
                          ),
                          "h1, h2, h3, h4, h5, h6": Style(
                            margin: Margins.only(top: 12, bottom: 8),
                            fontWeight: FontWeight.w600,
                          ),
                          "ul, ol": Style(
                            margin: Margins.symmetric(vertical: 8),
                            padding: HtmlPaddings.only(left: 20),
                          ),
                          "li": Style(margin: Margins.symmetric(vertical: 4)),
                          "img": Style(
                            width: Width(double.infinity),
                            margin: Margins.symmetric(vertical: 8),
                          ),
                          "a": Style(
                            color: Color(0xFF3C9CFF),
                            textDecoration: TextDecoration.underline,
                          ),
                        },
                        onLinkTap: (url, attributes, element) {
                          if (url != null) {
                            Get.snackbar('提示', '链接跳转功能开发中');
                          }
                        },
                      ),
                  ],
                ),
              ),

              // 元信息
              Container(
                margin: EdgeInsets.only(
                  left: AppConstants.spacingMedium,
                  right: AppConstants.spacingMedium,
                  bottom: AppConstants.spacingMedium,
                ),
                padding: EdgeInsets.all(AppConstants.spacingMedium),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(
                    AppConstants.radiusMedium,
                  ),
                ),
                child: Column(
                  children: [
                    if (notice.publisher != null &&
                        notice.publisher!.isNotEmpty)
                      _buildMetaItem('发布单位', notice.publisher!),

                    if (notice.publishDate != null &&
                        notice.publishDate!.isNotEmpty)
                      _buildMetaItem('发布时间', notice.publishDate!),

                    if (notice.readCount != null)
                      _buildMetaItem(
                        '阅读量',
                        '${notice.readCount}',
                        isLast: true,
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildMetaItem(String label, String value, {bool isLast = false}) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$label：',
            style: TextStyle(fontSize: 14, color: Color(0xFF969799)),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(fontSize: 14, color: Color(0xFF323233)),
            ),
          ),
        ],
      ),
    );
  }
}
