import 'package:flutter/material.dart';
import 'package:y_flutter/app/widgets/y_tabbar/y_tabbar.dart';
import 'package:y_flutter/app/widgets/y_text/y_text.dart';
import 'package:y_flutter/app/core/styles/y_design_tokens.dart';
import 'shared_showcase.dart';

class YTabsShowcase extends StatefulWidget {
  const YTabsShowcase({super.key});

  @override
  State<YTabsShowcase> createState() => _YTabsShowcaseState();
}

class _YTabsShowcaseState extends State<YTabsShowcase> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ShowcaseSection(
          title: '标签页 (YTabs)',
          demo: SizedBox(
            height: 200,
            child: YTabs(
              currentIndex: _index,
              onTap: (i) => setState(() => _index = i),
              tabs: const ['精选', '直播', '数码', '家电', '服饰'],
              children: const [
                Center(child: YText('精选商品流')),
                Center(child: YText('正在直播中...')),
                Center(child: YText('数码产品分类')),
                Center(child: YText('家电大促专场')),
                Center(child: YText('春季服饰新品')),
              ],
            ),
          ),
          codeSnippet: '''YTabs(
  currentIndex: _index,
  onTap: (i) => setState(() => _index = i),
  tabs: ['全部', '进行中', '已完成'],
  children: [
    Center(child: Text('全部内容')),
    Center(child: Text('进行中内容')),
    Center(child: Text('已完成内容')),
  ],
)''',
          params: const {
            'tabs': 'List<String> — 标签文本列表（必填）',
            'children': 'List<Widget> — 对应的内容页面（必填）',
            'currentIndex': 'int — 当前激活项索引',
            'onTap': 'ValueChanged<int>? — 切换回调',
            'isScrollable': 'bool — 是否可横向滚动',
          },
        ),
      ],
    );
  }
}
