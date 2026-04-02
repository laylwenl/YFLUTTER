import 'package:flutter/material.dart';
import 'package:y_flutter/app/core/styles/y_design_tokens.dart';
import 'package:y_flutter/app/widgets/y_tag/y_tag.dart';
import 'package:y_flutter/app/widgets/y_space/y_space.dart';
import 'shared_showcase.dart';

class YTagShowcase extends StatelessWidget {
  const YTagShowcase({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ShowcaseSection(
          title: '基础标签',
          demo: const YSpace(
            wrap: true,
            children: [
              YTag('标签一', type: YAlertType.info),
              YTag('标签二', type: YAlertType.success),
              YTag('标签三', type: YAlertType.warning),
              YTag('标签四', type: YAlertType.error),
            ],
          ),
          codeSnippet: '''
// 基础标签
YTag('待付款'),

// 不同类型的语义化标签
const YTag('成功', type: YTagType.success),
const YTag('警告', type: YTagType.warning),
const YTag('错误', type: YTagType.danger),

// 空心/描边样式
const YTag('空心标签', plain: true),

// 可关闭标签
YTag(
  '可关闭',
  showClose: true,
  onClose: () => print('关闭了'),
),
''',
          params: const {
            'text': 'String - 标签内容 (第一参数)',
            'type': 'YAlertType - info, success, warning, error',
            'size': 'YTagSize - small, medium, large',
            'isOutline': 'bool - 是否为镂空样式',
          },
        ),
        ShowcaseSection(
          title: '不同尺寸与样式',
          demo: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              YSpace(
                children: [
                   YTag('Small', size: YTagSize.small),
                   YTag('Medium', size: YTagSize.medium),
                   YTag('Large', size: YTagSize.large),
                ],
              ),
              SizedBox(height: 16),
              YSpace(
                children: [
                   YTag('镂空标签', isOutline: true, type: YAlertType.info),
                   YTag('镂空成功', isOutline: true, type: YAlertType.success),
                ],
              ),
            ],
          ),
          codeSnippet: '''
YTag('Small', size: YTagSize.small),
YTag('镂空标签', isOutline: true),
''',
        ),
      ],
    );
  }
}
