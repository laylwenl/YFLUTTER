import 'package:flutter/material.dart';
import 'package:y_flutter/app/widgets/y_layout/y_grid.dart';
import 'package:y_flutter/app/widgets/y_text/y_text.dart';
import 'shared_showcase.dart';

class YGridShowcase extends StatelessWidget {
  const YGridShowcase({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ShowcaseSection(
          title: '基础栅格 (YRow / YCol)',
          demo: const Column(
            children: [
              YRow(
                gutter: 16,
                children: [
                  YCol(span: 12, child: _Box('Col-12', color: Colors.blue)),
                  YCol(span: 12, child: _Box('Col-12', color: Colors.blue)),
                ],
              ),
              SizedBox(height: 16),
              YRow(
                gutter: 16,
                children: [
                  YCol(span: 8, child: _Box('Col-8', color: Colors.orange)),
                  YCol(span: 8, child: _Box('Col-8', color: Colors.orange)),
                  YCol(span: 8, child: _Box('Col-8', color: Colors.orange)),
                ],
              ),
            ],
          ),
          codeSnippet: '''
YRow(
  gutter: 16,
  children: [
    YCol(span: 12, child: ...),
    YCol(span: 12, child: ...),
  ],
)
''',
          params: const {
            'gutter': 'double - 栅格间距',
            'justify': 'MainAxisAlignment - 水平对齐',
            'align': 'CrossAxisAlignment - 垂直对齐',
            'span': 'int - 占位格数 (共24格)',
            'offset': 'int - 左侧偏移格数',
          },
        ),
        ShowcaseSection(
          title: '偏移与不均匀布局',
          demo: const YRow(
            gutter: 16,
            children: [
              YCol(span: 6, child: _Box('6', color: Colors.green)),
              YCol(span: 6, offset: 6, child: _Box('6 Offset 6', color: Colors.green)),
              YCol(span: 6, child: _Box('6', color: Colors.green)),
            ],
          ),
          codeSnippet: '''
// 基础宫格布局：自动计算各列宽度
YGrid(
  columnCount: 3, // 列数
  spacing: 12, // 间距
  children: [
    Container(color: Colors.blue, height: 50),
    Container(color: Colors.red, height: 50),
    Container(color: Colors.green, height: 50),
  ],
),
''',
        ),
      ],
    );
  }
}

class _Box extends StatelessWidget {
  final String text;
  final Color color;
  const _Box(this.text, {required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40,
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        border: Border.all(color: color.withOpacity(0.3)),
        borderRadius: BorderRadius.circular(4),
      ),
      alignment: Alignment.center,
      child: YText(text, type: YTextType.primary),
    );
  }
}
