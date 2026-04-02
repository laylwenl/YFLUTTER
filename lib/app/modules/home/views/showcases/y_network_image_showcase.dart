import 'package:flutter/material.dart';
import 'package:y_flutter/app/widgets/y_network_image/y_network_image.dart';
import 'package:y_flutter/app/widgets/y_space/y_space.dart';
import 'shared_showcase.dart';

class YNetworkImageShowcase extends StatelessWidget {
  const YNetworkImageShowcase({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ShowcaseSection(
          title: '基础用法',
          demo: const YNetworkImage(
            imageUrl: 'https://images.unsplash.com/photo-1513104890138-7c749659a591?w=400',
            width: double.infinity,
            height: 200,
          ),
          codeSnippet: '''
YNetworkImage(
  imageUrl: 'https://...',
  width: double.infinity,
  height: 200,
)
''',
          params: const {
            'imageUrl': 'String - 图片 URL',
            'width': 'double? - 宽度',
            'height': 'double? - 高度',
            'fit': 'BoxFit - 缩放模式，默认 BoxFit.cover',
            'borderRadius': 'BorderRadius? - 圆角',
            'errorText': 'String - 加载失败时的提示文字',
          },
        ),
        ShowcaseSection(
          title: '圆角图片',
          demo: const YSpace(
            wrap: true,
            children: [
              YNetworkImage(
                imageUrl: 'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=200',
                width: 100,
                height: 100,
                borderRadius: BorderRadius.all(Radius.circular(8)),
              ),
              YNetworkImage(
                imageUrl: 'https://images.unsplash.com/photo-1567620905732-2d1ec7bb7445?w=200',
                width: 100,
                height: 100,
                borderRadius: BorderRadius.all(Radius.circular(50)),
              ),
            ],
          ),
          codeSnippet: '''
YNetworkImage(
  imageUrl: 'https://...',
  width: 100,
  height: 100,
  borderRadius: BorderRadius.circular(50),
)
''',
        ),
        ShowcaseSection(
          title: '加载失败',
          demo: const YNetworkImage(
            imageUrl: 'https://bad_url.com/image.jpg',
            width: double.infinity,
            height: 150,
          ),
          codeSnippet: '''
// 基础网络图片：带渐入效果和缓存
YNetworkImage(
  url: 'https://example.com/item.jpg',
  width: 120,
  height: 120,
  fit: BoxFit.cover,
),

// 自定义占位图和错误图
YNetworkImage(
  url: 'https://invalid-url.com/broken.jpg',
  placeholder: Center(child: CircularProgressIndicator()),
  errorWidget: Icon(Icons.broken_image, color: Colors.grey),
),
''',
        ),
      ],
    );
  }
}
