import 'package:flutter/material.dart';
import 'package:y_flutter/app/widgets/y_fab/y_fab.dart';

import 'shared_showcase.dart';

class YFabShowcase extends StatelessWidget {
  const YFabShowcase({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ShowcaseSection(
          title: '悬浮按钮 (YFab)',
          demo: Center(
            child: YFab(
              icon: Icons.add_rounded,
              onPressed: () {},
            ),
          ),
          codeSnippet: '''
// 基础悬浮按钮
YFab(
  icon: Icons.add,
  onPressed: () => print('点击了新增'),
),

// 带背景色和不同图标的悬浮按钮
YFab(
  icon: Icons.message,
  backgroundColor: YDesignTokens.primary,
  onPressed: () {},
),
''',
          params: const {
            'icon': 'IconData - 中心图标',
            'onPressed': 'VoidCallback - 点击回调',
            'backgroundColor': 'Color? - 背景颜色',
          },
        ),
      ],
    );
  }
}
