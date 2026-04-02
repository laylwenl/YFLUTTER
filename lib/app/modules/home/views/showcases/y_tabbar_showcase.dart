import 'package:flutter/material.dart';
import 'package:y_flutter/app/widgets/y_tabbar/y_tabbar.dart';
import 'package:y_flutter/app/widgets/y_text/y_text.dart';
import 'shared_showcase.dart';

class YTabbarShowcase extends StatefulWidget {
  const YTabbarShowcase({super.key});

  @override
  State<YTabbarShowcase> createState() => _YTabbarShowcaseState();
}

class _YTabbarShowcaseState extends State<YTabbarShowcase> {
  int _tabbarIndex = 0;
  int _tabsIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ShowcaseSection(
          title: '底部标签栏 (YTabbar)',
          demo: YTabbar(
            currentIndex: _tabbarIndex,
            onTap: (index) => setState(() => _tabbarIndex = index),
            items: const [
              YTabbarItem(icon: Icons.home_rounded, label: '首页'),
              YTabbarItem(icon: Icons.grid_view_rounded, label: '分类'),
              YTabbarItem(icon: Icons.person_rounded, label: '我的'),
            ],
          ),
          codeSnippet: '''
// 基础底部导航栏：包含 4 个常用菜单项
YTabbar(
  currentIndex: _index,
  onTap: (i) => setState(() => _index = i),
  items: const [
    YTabbarItem(icon: Icons.home, label: '首页'),
    YTabbarItem(icon: Icons.list_alt, label: '订单'),
    YTabbarItem(icon: Icons.notifications, label: '通知'),
    YTabbarItem(icon: Icons.person, label: '用户'),
  ],
),
''',
          params: const {
            'currentIndex': 'int - 当前选中的索引',
            'items': 'List<YTabbarItem> - 标签项列表',
            'onTap': 'ValueChanged<int>? - 点击回调',
            'backgroundColor': 'Color? - 背景颜色',
          },
        ),
      ],
    );
  }
}
