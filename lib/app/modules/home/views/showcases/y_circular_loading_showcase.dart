import 'package:flutter/material.dart';
import 'package:y_flutter/app/widgets/y_circular_loading/y_circular_loading.dart';
import 'shared_showcase.dart';

class YCircularLoadingShowcase extends StatelessWidget {
  const YCircularLoadingShowcase({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        ShowcaseSection(
          title: '循环加载 (YCircularLoading)',
          demo: Column(
            children: [
              YCircularLoading(size: 32),
              SizedBox(height: 16),
              YCircularLoading(message: '数据正在初始化...', size: 24),
            ],
          ),
          codeSnippet: '''
// 基础圆圈加载自旋：常用于局部加载
YCircularLoading(),

// 设置自定义颜色和粗细
YCircularLoading(
  color: YDesignTokens.primary,
  strokeWidth: 4,
  size: 32,
),

// 带有进度的圆形加载
YCircularLoading(
  value: 0.65, // 固定进度显示
  color: YDesignTokens.success,
),
''',
          params: {
            'message': 'String? - 加载文案',
            'size': 'double - 指示器大小',
            'color': 'Color? - 指示器颜色',
          },
        ),
      ],
    );
  }
}
