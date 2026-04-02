import 'package:flutter/material.dart';
import 'package:y_flutter/app/widgets/y_drawer/y_drawer.dart';
import 'package:y_flutter/app/widgets/y_button/y_button.dart';
import 'package:y_flutter/app/core/styles/y_design_tokens.dart';
import 'shared_showcase.dart';

class YDrawerShowcase extends StatelessWidget {
  const YDrawerShowcase({super.key});

  void _openDrawer(BuildContext context, {bool withTitle = true}) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: '关闭抽屉',
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 250),
      pageBuilder: (ctx, anim1, anim2) {
        return Align(
          alignment: Alignment.centerLeft,
          child: SlideTransition(
            position: Tween<Offset>(begin: const Offset(-1, 0), end: Offset.zero)
                .animate(CurvedAnimation(parent: anim1, curve: Curves.easeOut)),
            child: YDrawer(
              title: withTitle ? '导航菜单' : null,
              width: 260,
              child: ListView(
                children: [
                  _DrawerItem(icon: Icons.home_rounded, label: '首页'),
                  _DrawerItem(icon: Icons.person_rounded, label: '个人中心'),
                  _DrawerItem(icon: Icons.shopping_bag_rounded, label: '订单管理'),
                  _DrawerItem(icon: Icons.favorite_rounded, label: '我的收藏'),
                  const Divider(height: 1),
                  _DrawerItem(icon: Icons.settings_rounded, label: '设置'),
                  _DrawerItem(icon: Icons.help_outline_rounded, label: '帮助与反馈'),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ShowcaseSection(
          title: '带标题的侧边抽屉',
          demo: YButton(
            text: '打开侧边栏',
            icon: Icons.menu_rounded,
            onPressed: () => _openDrawer(context, withTitle: true),
          ),
          codeSnippet: '''// 在 Scaffold 中使用
Scaffold(
  drawer: YDrawer(
    title: '导航菜单',
    child: ListView(
      children: [
        ListTile(title: Text('首页')),
        ListTile(title: Text('设置')),
      ],
    ),
  ),
  // ...
)

// 或通过 showGeneralDialog 弹出
showGeneralDialog(
  context: context,
  barrierDismissible: true,
  pageBuilder: (ctx, anim, _) => Align(
    alignment: Alignment.centerLeft,
    child: SlideTransition(
      position: Tween(begin: Offset(-1, 0), end: Offset.zero)
          .animate(anim),
      child: YDrawer(title: '标题', child: ...),
    ),
  ),
);''',
          params: const {
            'child': 'Widget — 抽屉内容（必填）',
            'title': 'String? — 抽屉标题，传入后自动显示标头区域',
            'width': 'double — 抽屉宽度，默认 280',
          },
        ),
        ShowcaseSection(
          title: '无标题侧边抽屉',
          demo: YButton(
            text: '打开无标题抽屉',
            type: YButtonType.outline,
            icon: Icons.menu_open_rounded,
            onPressed: () => _openDrawer(context, withTitle: false),
          ),
          codeSnippet: '''
// 基础抽屉菜单：从侧边滑入
YDrawer(
  title: '功能菜单',
  child: ListView(
    children: [
      YCell(title: '设置'),
      YCell(title: '隐私'),
      YCell(title: '关于'),
    ],
  ),
),
''',
        ),
      ],
    );
  }
}

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String label;
  const _DrawerItem({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, size: 20, color: YDesignTokens.primary),
      title: Text(label, style: const TextStyle(fontSize: 14)),
      onTap: () => Navigator.of(context).pop(),
      dense: true,
    );
  }
}
