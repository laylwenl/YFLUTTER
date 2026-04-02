import 'package:flutter/material.dart';
import 'package:y_flutter/app/widgets/y_breadcrumb/y_breadcrumb.dart';

import 'shared_showcase.dart';

class YBreadcrumbShowcase extends StatelessWidget {
  const YBreadcrumbShowcase({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ShowcaseSection(
          title: '面包屑导航 (YBreadcrumb)',
          demo: YBreadcrumb(
            items: [
              YBreadcrumbItem(label: '首页', onTap: () {}),
              YBreadcrumbItem(label: '组件库', onTap: () {}),
              const YBreadcrumbItem(label: '面包屑'),
            ],
          ),
          codeSnippet: '''
// 基础面包屑
YBreadcrumb(
  items: const [
    YBreadcrumbItem(label: '首页', onClick: () {}),
    YBreadcrumbItem(label: '商品列表', onClick: () {}),
    YBreadcrumbItem(label: '商品详情'),
  ],
),

// 自定义分隔符
YBreadcrumb(
  separator: Icon(Icons.arrow_right, size: 16),
  items: const [
    YBreadcrumbItem(label: '设置'),
    YBreadcrumbItem(label: '个人资料'),
  ],
),
''',
          params: const {
            'items': 'List<YBreadcrumbItem> - 面包屑路径项',
            'separator': 'Widget? - 自定义分隔符',
          },
        ),
      ],
    );
  }
}
