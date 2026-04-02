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
// 基础搜索栏：常用于列表页顶部
YSearchBar(
  hintText: '搜索商品名称...',
  onSearch: (val) => print('搜索关键词: \$val'),
  onClear: () => print('清除搜索'),
),

// 始终显示取消按钮
YSearchBar(
  showCancel: true,
  onCancel: () => Navigator.pop(context),
),

// 基础搜索框，支持即时搜索和提交触发
YSearchBar(
  controller: _controller, // 控制文本输入
  placeholder: '搜索关键词...', // 默认提示词
  onChanged: (v) {
    // 监听输入框内容变化，可用于搜索建议
    print('当前输入: \$v');
  },
  onSubmitted: (v) {
    // 按下 Enter/搜索键时的回调
    YToast.show(context, message: '开始搜索: \$v');
  },
  onCancel: () {
    // 点击取消按钮（若显示）的回调
    _controller.clear();
  },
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
