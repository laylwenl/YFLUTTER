import 'package:flutter/material.dart';
import 'package:y_flutter/app/widgets/y_search_bar/y_search_bar.dart';
import 'package:y_flutter/app/widgets/y_toast/y_toast.dart';
import 'shared_showcase.dart';

class YSearchBarShowcase extends StatefulWidget {
  const YSearchBarShowcase({super.key});

  @override
  State<YSearchBarShowcase> createState() => _YSearchBarShowcaseState();
}

class _YSearchBarShowcaseState extends State<YSearchBarShowcase> {
  final TextEditingController _controller = TextEditingController();
  double _sliderValue = 50.0;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ShowcaseSection(
          title: '基础搜索框',
          demo: YSearchBar(
            controller: _controller,
            onChanged: (v) => print('Search: \$v'),
            onSubmitted: (v) => YToast.show(context, message: '搜索: \$v'),
          ),
          codeSnippet: '''
YSearchBar(
  controller: _controller,
  onChanged: (v) => print(v),
  onSubmitted: (v) => YToast.show(context, message: v),
)
''',
          params: const {
            'controller': 'TextEditingController? - 文本控制器',
            'placeholder': 'String - 提示文字',
            'showCancel': 'bool - 是否显示取消按钮',
            'onChanged': 'ValueChanged<String>? - 内容改变回调',
            'onSubmitted': 'ValueChanged<String>? - 提交搜索回调',
            'onCancel': 'VoidCallback? - 取消点击回调',
          },
        ),
      ],
    );
  }
}
