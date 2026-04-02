import 'package:flutter/material.dart';
import 'package:y_flutter/app/widgets/y_cell/y_cell.dart';
import 'package:y_flutter/app/widgets/y_toast/y_toast.dart';
import 'shared_showcase.dart';

class YCellShowcase extends StatelessWidget {
  const YCellShowcase({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ShowcaseSection(
          title: '基础单元格',
          demo: YCell(
            title: '单元格',
            note: '内容',
            onTap: () => YToast.show(context, message: '点击了单元格'),
          ),
          codeSnippet: '''
// 基础单元格：常用于设置页或个人中心
YCell(
  title: '个人资料',
  value: '查看详情',
  isLink: true,
  onClick: () => print('进入中心'),
),

// 带图标和额外内容的单元格
YCell(
  title: '系统通知',
  icon: Icons.notifications,
  extra: YBadge(dot: true), // 在右侧显示红点
),
''',
          params: const {
            'title': 'String - 左侧标题 (必填)',
            'note': 'String? - 右侧内容/提示',
            'description': 'String? - 标题下方的详细描述',
            'leftIcon': 'IconData? - 左侧图标',
            'rightIcon': 'Widget? - 右侧自定义组件',
            'showDivider': 'bool - 是否显示底部侧分割线，默认为 true',
            'onTap': 'VoidCallback? - 点击回调',
          },
        ),
        ShowcaseSection(
          title: '带图标与描述',
          demo: const YCell(
            title: '单元格',
            description: '描述信息放在标题下方',
            leftIcon: Icons.person_outline_rounded,
            note: '内容',
          ),
          codeSnippet: '''
YCell(
  title: '单元格',
  description: '描述信息内容',
  leftIcon: Icons.person_outline_rounded,
  note: '内容',
)
''',
        ),
        ShowcaseSection(
          title: '单元格组 (YCellGroup)',
          demo: const YCellGroup(
            title: '分组标题',
            children: [
              YCell(title: '单元格 1', note: '内容'),
              YCell(title: '单元格 2', note: '内容'),
            ],
          ),
          codeSnippet: '''
YCellGroup(
  title: '分组标题',
  children: [
    YCell(title: '单元格 1', note: '内容'),
    YCell(title: '单元格 2', note: '内容'),
  ],
)
''',
        ),
        ShowcaseSection(
          title: '自定义显示',
          demo: const Column(
            children: [
              YCell(
                title: '带自定义右侧图标',
                rightIcon: Icon(Icons.arrow_forward_rounded, color: Colors.blue, size: 16),
              ),
              YCell(
                title: '纯标题',
                onTap: null,
              ),
            ],
          ),
          codeSnippet: '''
YCell(
  title: '带自定义右侧组件',
  rightIcon: Icon(Icons.arrow_forward_rounded),
)
''',
        ),
      ],
    );
  }
}
