import 'package:flutter/material.dart';
import 'package:y_flutter/app/widgets/y_avatar/y_avatar.dart';
import 'package:y_flutter/app/widgets/y_space/y_space.dart';
import 'shared_showcase.dart';

class YAvatarShowcase extends StatelessWidget {
  const YAvatarShowcase({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ShowcaseSection(
          title: '基础头像',
          demo: const YSpace(
            wrap: true,
            size: 24,
            children: [
              YAvatar(url: 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=100'),
              YAvatar(text: 'User'),
              YAvatar(icon: Icons.person_rounded),
            ],
          ),
          codeSnippet: '''
YAvatar(url: 'https://...'),
YAvatar(text: 'User'),
YAvatar(icon: Icons.person_rounded),
''',
          params: const {
            'url': 'String? - 图片 URL',
            'text': 'String? - 文本头像',
            'icon': 'IconData? - 图标头像',
            'size': 'double - 头像大小，默认为 40.0',
            'shape': 'YAvatarShape - circle (默认), square',
          },
        ),
        ShowcaseSection(
          title: '头像尺寸',
          demo: const YSpace(
            alignment: MainAxisAlignment.center,
            children: [
              YAvatar(text: 'S', size: 32),
              YAvatar(text: 'M', size: 40),
              YAvatar(text: 'L', size: 56),
              YAvatar(text: 'X', size: 80),
            ],
          ),
          codeSnippet: '''
// 图片头像
YAvatar(
  url: 'https://example.com/avatar.png',
  size: 40,
),

// 文字头像（自动背景色）
YAvatar(
  text: 'Admin',
  size: 40,
),

// 圆角矩形形状
YAvatar(
  text: 'Rect',
  shape: BoxShape.rectangle,
  borderRadius: 8,
),
''',
        ),
        ShowcaseSection(
          title: '头像形状',
          demo: const YSpace(
            children: [
              YAvatar(url: 'https://images.unsplash.com/photo-1539571696357-5a69c17a67c6?w=100', shape: YAvatarShape.circle),
              YAvatar(url: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=100', shape: YAvatarShape.square),
            ],
          ),
          codeSnippet: '''
YAvatar(url: '...', shape: YAvatarShape.circle),
YAvatar(url: '...', shape: YAvatarShape.square),
''',
        ),
      ],
    );
  }
}
