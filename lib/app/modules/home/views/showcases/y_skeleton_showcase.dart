import 'package:flutter/material.dart';
import 'package:y_flutter/app/widgets/y_skeleton/y_skeleton.dart';
import 'shared_showcase.dart';

class YSkeletonShowcase extends StatelessWidget {
  const YSkeletonShowcase({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ShowcaseSection(
          title: '基础骨架屏',
          demo: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              YSkeleton(width: 200, height: 24),
              SizedBox(height: 12),
              YSkeleton(width: double.infinity, height: 16),
              SizedBox(height: 8),
              YSkeleton(width: 150, height: 16),
            ],
          ),
          codeSnippet: '''
// 基础矩形骨架屏
YSkeleton(width: 200, height: 20),

// 圆形骨架屏 (通常用于头像)
YSkeleton(width: 50, height: 50, shape: BoxShape.circle),

// 复合骨架屏 (一行)
Row(
  children: [
    YSkeleton(width: 40, height: 40, borderRadius: 4),
    SizedBox(width: 12),
    Expanded(
      child: Column(
        children: [
          YSkeleton(height: 14),
          SizedBox(height: 8),
          YSkeleton(height: 14, width: 100),
        ],
      ),
    ),
  ],
),
''',
          params: const {
            'width': 'double? - 宽度',
            'height': 'double? - 高度',
            'borderRadius': 'BorderRadiusGeometry? - 圆角',
            'shape': 'BoxShape - rectangle (默认), circle',
            'baseColor': 'Color - 基础背景色',
            'highlightColor': 'Color - 动画高亮色',
            'duration': 'Duration - 动画周期',
          },
        ),
        ShowcaseSection(
          title: '头像与单元格骨架',
          demo: Row(
            children: [
              const YSkeleton(width: 48, height: 48, shape: BoxShape.circle),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const YSkeleton(width: 120, height: 18),
                    const SizedBox(height: 8),
                    YSkeleton(width: double.infinity, height: 14, borderRadius: BorderRadius.circular(2)),
                  ],
                ),
              ),
            ],
          ),
          codeSnippet: '''
YSkeleton(width: 48, height: 48, shape: BoxShape.circle),
''',
        ),
      ],
    );
  }
}
