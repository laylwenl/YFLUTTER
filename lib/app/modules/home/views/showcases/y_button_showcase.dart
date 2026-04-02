import 'package:flutter/material.dart';
import 'package:y_flutter/app/core/styles/y_design_tokens.dart';
import 'package:y_flutter/app/widgets/y_button/y_button.dart';
import 'package:y_flutter/app/widgets/y_space/y_space.dart';
import 'shared_showcase.dart';

class YButtonShowcase extends StatelessWidget {
  const YButtonShowcase({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ShowcaseSection(
          title: '按钮类型',
          demo: YSpace(
            wrap: true,
            children: [
              YButton(text: '主要按钮', type: YButtonType.primary, onPressed: () {}),
              YButton(text: '次要按钮', type: YButtonType.outline, onPressed: () {}),
              YButton(text: '普通按钮', type: YButtonType.text, onPressed: () {}),
              YButton(text: '危险按钮', type: YButtonType.danger, onPressed: () {}),
            ],
          ),
          codeSnippet: '''
// 使用 YSpace 统一管理按钮间距
YSpace(
  wrap: true, // 开启自动换行
  children: [
    // 主要按钮：用于页面主操作，强调感最强
    YButton(text: '主要按钮', type: YButtonType.primary, onPressed: () {}),
    // 次要按钮：用于次要操作，常用作辅助
    YButton(text: '次要按钮', type: YButtonType.outline, onPressed: () {}),
    // 普通按钮：无边框背景，视觉干扰最小
    YButton(text: '普通按钮', type: YButtonType.text, onPressed: () {}),
    // 危险按钮：用于危险或破坏性操作（如删除）
    YButton(text: '危险按钮', type: YButtonType.danger, onPressed: () {}),
  ],
)
''',
          params: const {
            'text': 'String - 按钮显示的文字',
            'type': 'YButtonType - primary, outline, text, danger',
            'onPressed': 'VoidCallback? - 点击回调，若为空则按钮禁用',
          },
        ),
        ShowcaseSection(
          title: '按钮尺寸',
          demo: YSpace(
            wrap: true,
            children: [
              YButton(text: '大尺寸', size: YButtonSize.large, onPressed: () {}),
              YButton(text: '默认尺寸', size: YButtonSize.medium, onPressed: () {}),
              YButton(text: '小尺寸', size: YButtonSize.small, onPressed: () {}),
            ],
          ),
          codeSnippet: '''
YSpace(
  wrap: true,
  children: [
    // 大尺寸按钮：高度 48px，常用于重要页面的通栏按钮
    YButton(text: '大尺寸', size: YButtonSize.large, onPressed: () {}),
    // 默认尺寸：高度 40px，适用大多数场景
    YButton(text: '默认尺寸', size: YButtonSize.medium, onPressed: () {}),
    // 小尺寸按钮：高度 32px，常用于表单项或卡片内的操作
    YButton(text: '小尺寸', size: YButtonSize.small, onPressed: () {}),
  ],
)
''',
          params: const {
            'size': 'YButtonSize - large, medium, small',
          },
        ),
        ShowcaseSection(
          title: '加载状态',
          demo: YSpace(
            wrap: true,
            children: [
              YButton(text: '加载中', type: YButtonType.primary, isLoading: true, onPressed: () {}),
              YButton(text: '加载中', type: YButtonType.outline, isLoading: true, onPressed: () {}),
              YButton(text: '加载中', isLoading: true, onPressed: () {}),
            ],
          ),
          codeSnippet: '''
YSpace(
  wrap: true,
  children: [
    // isLoading 设为 true 时，按钮会自动进入加载状态并禁用点击
    YButton(text: '加载中', type: YButtonType.primary, isLoading: true, onPressed: () {}),
    YButton(text: '加载中', type: YButtonType.outline, isLoading: true, onPressed: () {}),
    YButton(text: '加载中', isLoading: true, onPressed: () {}),
  ],
)
''',
          params: const {
            'isLoading': 'bool - 是否显示加载图标',
          },
        ),
      ],
    );
  }
}
