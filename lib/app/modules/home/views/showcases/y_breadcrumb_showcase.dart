import 'package:flutter/material.dart';
import 'package:y_flutter/app/widgets/y_steps/y_steps.dart'; // Contains YBreadcrumb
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
              YBreadcrumbItem(title: '首页', onTap: () {}),
              YBreadcrumbItem(title: '组件库', onTap: () {}),
              YBreadcrumbItem(title: '面包屑', onTap: null),
            ],
          ),
          codeSnippet: '''
YBreadcrumb(
  items: [
    YBreadcrumbItem(title: '首页', onTap: () {}),
    YBreadcrumbItem(title: '列表页', onTap: () {}),
    YBreadcrumbItem(title: '详情', onTap: null),
  ],
)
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
