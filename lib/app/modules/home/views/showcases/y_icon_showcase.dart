import 'package:flutter/material.dart';
import 'package:y_flutter/app/widgets/y_icon/y_icon.dart';
import 'package:y_flutter/app/widgets/y_space/y_space.dart';
import 'shared_showcase.dart';

class YIconShowcase extends StatelessWidget {
  const YIconShowcase({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ShowcaseSection(
          title: '基础图标',
          demo: const YSpace(
            wrap: true,
            size: 24,
            children: [
              YIcon(Icons.home),
              YIcon(Icons.search),
              YIcon(Icons.settings),
              YIcon(Icons.person),
              YIcon(Icons.favorite),
              YIcon(Icons.notifications),
            ],
          ),
          codeSnippet: '''
YSpace(
  wrap: true,
  size: 24,
  children: [
    YIcon(Icons.home),
    YIcon(Icons.search),
    YIcon(Icons.settings),
    YIcon(Icons.person),
  ],
)
''',
          params: const {
            'icon': 'IconData - 图标数据',
            'size': 'double - 图标大小，默认为 20.0',
            'color': 'Color? - 图标颜色，默认为主题色',
          },
        ),
        ShowcaseSection(
          title: '图标尺寸',
          demo: const YSpace(
            alignment: MainAxisAlignment.center,
            children: [
              YIcon(Icons.favorite, size: 16),
              YIcon(Icons.favorite, size: 24),
              YIcon(Icons.favorite, size: 32),
              YIcon(Icons.favorite, size: 48),
            ],
          ),
          codeSnippet: '''
YSpace(
  children: [
    YIcon(Icons.favorite, size: 16),
    YIcon(Icons.favorite, size: 24),
    YIcon(Icons.favorite, size: 32),
    YIcon(Icons.favorite, size: 48),
  ],
)
''',
        ),
        ShowcaseSection(
          title: '自定义颜色',
          demo: const YSpace(
            children: [
              YIcon(Icons.check_circle, color: Colors.green, size: 32),
              YIcon(Icons.error, color: Colors.red, size: 32),
              YIcon(Icons.warning, color: Colors.orange, size: 32),
              YIcon(Icons.info, color: Colors.blue, size: 32),
            ],
          ),
          codeSnippet: '''
YSpace(
  children: [
    YIcon(Icons.check_circle, color: Colors.green),
    YIcon(Icons.error, color: Colors.red),
    YIcon(Icons.warning, color: Colors.orange),
  ],
)
''',
        ),
      ],
    );
  }
}
