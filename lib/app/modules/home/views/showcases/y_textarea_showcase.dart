import 'package:flutter/material.dart';
import 'package:y_flutter/app/widgets/y_input/y_input.dart';
import 'package:y_flutter/app/core/styles/y_design_tokens.dart';
import 'shared_showcase.dart';

class YTextareaShowcase extends StatefulWidget {
  const YTextareaShowcase({super.key});

  @override
  State<YTextareaShowcase> createState() => _YTextareaShowcaseState();
}

class _YTextareaShowcaseState extends State<YTextareaShowcase> {
  final TextEditingController _controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ShowcaseSection(
          title: '基础文本域 (YTextarea)',
          demo: YTextarea(
            controller: _controller,
            placeholder: '请输入详细描述内容...',
            maxLength: 200,
          ),
          codeSnippet: '''YTextarea(
  controller: _controller,
  placeholder: '请输入...',
  maxLength: 200,
  maxLines: 4,     // 默认 4 行
  minLines: 2,     // 默认 2 行
  showCount: true, // 显示字数限制
)''',
          params: const {
            'controller': 'TextEditingController? — 控制器',
            'placeholder': 'String? — 提示文字',
            'maxLength': 'int? — 最大字符数',
            'maxLines': 'int — 最大行数，默认 4',
            'minLines': 'int — 最小行数，默认 2',
            'showCount': 'bool — 是否显示右下角字数统计',
          },
        ),
      ],
    );
  }
}
