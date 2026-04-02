import 'package:flutter/material.dart';
import 'package:y_flutter/app/widgets/y_text/y_text.dart';
import 'shared_showcase.dart';

class YTextShowcase extends StatelessWidget {
  const YTextShowcase({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ShowcaseSection(
          title: '基础文本 (YText)',
          demo: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              YText('Body 文本 (默认)'),
              YText('Secondary 文本', type: YTextType.secondary),
              YText('Success 文本', type: YTextType.success),
              YText('Warning 文本', type: YTextType.warning),
              YText('Error 文本', type: YTextType.error),
              YText('Primary 文本', type: YTextType.primary),
            ],
          ),
          codeSnippet: '''
// 基础文本：支持多种预设字型
YText('这是一段基础正文文本'),

// 标题字型
YText('页面大标题', type: YTextType.titleLarge),

// 语义化颜色
YText('成功提示文本', colorType: YTextColorType.success),
YText('次要辅助说明', colorType: YTextColorType.secondary),

// 限制行数并显示省略号
YText(
  '这是一段非常长的文本内容，我们希望它只显示一行，超出部分自动显示为省略号...',
  maxLines: 1,
  overflow: TextOverflow.ellipsis,
),
''',
          params: const {
            'text': 'String - 文本内容 (第一参数)',
            'type': 'YTextType - body, secondary, success, warning, error, primary',
            'fontSize': 'double? - 字体大小',
            'fontWeight': 'FontWeight? - 字体粗细',
            'maxLines': 'int? - 最大行数',
            'overflow': 'TextOverflow? - 溢出处理',
            'textAlign': 'TextAlign? - 对齐方式',
          },
        ),
        ShowcaseSection(
          title: '对齐方式',
          demo: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              YText('居中对齐文本' * 3, textAlign: TextAlign.center),
            ],
          ),
          codeSnippet: '''
YText('居中对齐文本', textAlign: TextAlign.center),
''',
        ),
        ShowcaseSection(
          title: '文本截断',
          demo: const SizedBox(
            width: 200,
            child: YText(
              '这是一段非常长的文本，我们限制它只显示一行，超出部分将显示省略号。这是一段非常长的文本，我们限制它只显示一行，超出部分将显示省略号。',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          codeSnippet: '''
YText(
  '非常长的文本...',
  maxLines: 1,
  overflow: TextOverflow.ellipsis,
),
''',
        ),
      ],
    );
  }
}
