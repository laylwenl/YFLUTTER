import 'package:flutter/material.dart';
import 'package:y_flutter/app/widgets/y_pagination/y_pagination.dart';
import 'package:y_flutter/app/core/styles/y_design_tokens.dart';
import 'shared_showcase.dart';

class YPaginationShowcase extends StatefulWidget {
  const YPaginationShowcase({super.key});

  @override
  State<YPaginationShowcase> createState() => _YPaginationShowcaseState();
}

class _YPaginationShowcaseState extends State<YPaginationShowcase> {
  int _currentPage = 1;
  int _currentPage2 = 3;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ShowcaseSection(
          title: '基础分页',
          demo: YPagination(
            current: _currentPage,
            total: 100,
            pageSize: 10,
            onChanged: (page) => setState(() => _currentPage = page),
          ),
          codeSnippet: '''
// 基础分页器：处理页码切换
YPagination(
  total: 100, // 总条目数
  current: 1, // 当前页码
  pageSize: 10, // 每页条数
  onPageChange: (page) => print('切换到第 \$page 页'),
),
''',
          params: const {
            'current': 'int — 当前页码 (1-indexed)',
            'total': 'int — 总数据条数',
            'pageSize': 'int — 每页条数，默认为 10',
            'onChanged': 'ValueChanged<int>? — 页码改变回调',
          },
        ),
        ShowcaseSection(
          title: '少量数据分页',
          demo: YPagination(
            current: _currentPage2,
            total: 50,
            pageSize: 10,
            onChanged: (page) => setState(() => _currentPage2 = page),
          ),
          codeSnippet: '''// 总页数 ≤ 1 时自动隐藏组件
YPagination(
  current: _currentPage,
  total: 50,
  pageSize: 10,
  onChanged: (page) => setState(() => _currentPage = page),
)''',
        ),
      ],
    );
  }
}
