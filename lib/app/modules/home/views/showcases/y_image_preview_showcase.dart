import 'package:flutter/material.dart';
import 'package:y_flutter/app/widgets/y_image_preview/y_image_preview.dart';
import 'package:y_flutter/app/widgets/y_button/y_button.dart';
import 'shared_showcase.dart';

class YImagePreviewShowcase extends StatelessWidget {
  const YImagePreviewShowcase({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ShowcaseSection(
          title: '基础图片预览 (YImagePreview)',
          demo: Center(
            child: YButton(
              text: '全屏查看单图',
              icon: Icons.zoom_in_rounded,
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const YImagePreview(
                    imageUrl: 'https://images.unsplash.com/photo-1517849845537-4d257902454a?w=1200',
                  ),
                ),
              ),
            ),
          ),
          codeSnippet: '''
Navigator.of(context).push(
  MaterialPageRoute(
    builder: (_) => YImagePreview(
      imageUrl: 'https://...',
    ),
  ),
);
''',
          params: const {
            'imageUrl': 'String - 图片的 URL 或本地路径 (必填)',
          },
        ),
      ],
    );
  }
}
