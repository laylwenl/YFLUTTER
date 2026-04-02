import 'package:flutter/material.dart';
import 'package:y_flutter/app/widgets/y_image_preview/y_gallery_preview.dart';
import 'package:y_flutter/app/widgets/y_button/y_button.dart';
import 'package:y_flutter/app/core/styles/y_design_tokens.dart';
import 'shared_showcase.dart';

class YGalleryPreviewShowcase extends StatelessWidget {
  const YGalleryPreviewShowcase({super.key});

  static const List<String> _demoImages = [
    'https://picsum.photos/seed/gallery1/800/600',
    'https://picsum.photos/seed/gallery2/800/600',
    'https://picsum.photos/seed/gallery3/800/600',
    'https://picsum.photos/seed/gallery4/800/600',
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ShowcaseSection(
          title: '图片预览 (YGalleryPreview)',
          demo: Column(
            children: [
              // 缩略图网格，点击打开预览
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                  childAspectRatio: 1.2,
                ),
                itemCount: _demoImages.length,
                itemBuilder: (context, index) {
                  return GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => YGalleryPreview(
                          imageUrls: _demoImages,
                          initialIndex: index,
                        ),
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(YDesignTokens.radiusM),
                      child: Image.network(
                        _demoImages[index],
                        fit: BoxFit.cover,
                        loadingBuilder: (_, child, progress) {
                          if (progress == null) return child;
                          return Container(
                            color: const Color(0xFFF0F0F0),
                            child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                          );
                        },
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
              const Text(
                '点击图片进入全屏预览，支持左右滑动和双指缩放',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: YDesignTokens.textSecondary),
              ),
            ],
          ),
          codeSnippet: '''// 跳转到图片预览页
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (_) => YGalleryPreview(
      imageUrls: [
        'https://example.com/img1.jpg',
        'https://example.com/img2.jpg',
      ],
      initialIndex: 0, // 初始展示第几张
    ),
  ),
);''',
          params: const {
            'imageUrls': 'List<String> — 图片 URL 列表（必填）',
            'initialIndex': 'int — 初始展示的图片下标，默认 0',
          },
        ),
        ShowcaseSection(
          title: '单图预览入口',
          demo: Center(
            child: YButton(
              text: '全屏预览单张图片',
              icon: Icons.zoom_out_map_rounded,
              type: YButtonType.outline,
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => YGalleryPreview(
                    imageUrls: const ['https://picsum.photos/seed/single/1200/900'],
                  ),
                ),
              ),
            ),
          ),
          codeSnippet: '''YGalleryPreview(
  imageUrls: ['https://your-image.jpg'],
)''',
        ),
      ],
    );
  }
}
