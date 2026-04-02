import 'package:flutter/material.dart';
import 'package:y_flutter/app/widgets/y_menu/y_menu.dart';
import 'package:y_flutter/app/widgets/y_button/y_button.dart';
import 'package:y_flutter/app/widgets/y_toast/y_toast.dart';
import 'package:y_flutter/app/core/styles/y_design_tokens.dart';
import 'shared_showcase.dart';

class YMenuShowcase extends StatelessWidget {
  const YMenuShowcase({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ShowcaseSection(
          title: '基础菜单',
          demo: YMenu(
            onSelected: (value) => YToast.show(context, message: '选中：$value'),
            items: const [
              YMenuItem(value: 'edit', label: '编辑', icon: Icons.edit_rounded),
              YMenuItem(value: 'copy', label: '复制', icon: Icons.copy_rounded),
              YMenuItem(value: 'share', label: '分享', icon: Icons.share_rounded),
            ],
            child: YButton(
              text: '操作菜单',
              icon: Icons.more_horiz_rounded,
              type: YButtonType.outline,
              onPressed: null,
            ),
          ),
          codeSnippet: '''YMenu(
  onSelected: (value) => print(value),
  items: const [
    YMenuItem(value: 'edit', label: '编辑', icon: Icons.edit_rounded),
    YMenuItem(value: 'copy', label: '复制', icon: Icons.copy_rounded),
    YMenuItem(value: 'share', label: '分享', icon: Icons.share_rounded),
  ],
  child: YButton(text: '操作菜单', onPressed: null),
)''',
          params: const {
            'items': 'List<YMenuItem> — 菜单项列表（必填）',
            'child': 'Widget — 触发菜单的子组件（必填）',
            'onSelected': 'ValueChanged<String>? — 选中某项时的回调，返回 value',
            'placement': 'YMenuPlacement — 弹出位置，默认 bottomRight',
          },
        ),
        ShowcaseSection(
          title: '带危险操作与分割线',
          demo: YMenu(
            onSelected: (value) => YToast.show(context, message: '选中：$value'),
            items: const [
              YMenuItem(value: 'profile', label: '个人信息', icon: Icons.person_rounded),
              YMenuItem(value: 'password', label: '修改密码', icon: Icons.lock_rounded),
              YMenuItem(value: 'divider1', label: '', isDivider: true),
              YMenuItem(value: 'logout', label: '退出登录', icon: Icons.logout_rounded, isDanger: true),
            ],
            child: YButton(
              text: '账户操作',
              icon: Icons.account_circle_rounded,
              type: YButtonType.primary,
              onPressed: null,
            ),
          ),
          codeSnippet: '''
// 基础侧边菜单项：常用于应用主体导航
YMenu(
  items: [
    YMenuItem(title: '首页', icon: Icons.home),
    YMenuItem(title: '订单', icon: Icons.list_alt),
    YMenuItem(title: '我的', icon: Icons.person),
  ],
  onSelected: (index) => print('切换到第 \$index 项'),
),
''',
        ),
        ShowcaseSection(
          title: '禁用状态',
          demo: YMenu(
            onSelected: (value) => YToast.show(context, message: '选中：$value'),
            items: const [
              YMenuItem(value: 'active', label: '可用选项', icon: Icons.check_circle_rounded),
              YMenuItem(value: 'disabled', label: '已禁用选项', icon: Icons.block_rounded, isDisabled: true),
              YMenuItem(value: 'another', label: '另一个选项', icon: Icons.star_rounded),
            ],
            child: const Icon(Icons.more_vert_rounded, color: YDesignTokens.textBody),
          ),
          codeSnippet: '''YMenuItem(
  value: 'disabled',
  label: '已禁用',
  isDisabled: true, // 灰色显示，不可点击
)''',
        ),
      ],
    );
  }
}
