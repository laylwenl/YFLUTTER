import 'package:flutter/material.dart';
import 'package:y_flutter/app/widgets/y_tree/y_tree.dart';
import 'package:y_flutter/app/widgets/y_toast/y_toast.dart';
import 'shared_showcase.dart';

class YTreeShowcase extends StatefulWidget {
  const YTreeShowcase({super.key});

  @override
  State<YTreeShowcase> createState() => _YTreeShowcaseState();
}

class _YTreeShowcaseState extends State<YTreeShowcase> {
  final List<YTreeNode> _nodes = [
    YTreeNode(
      label: '根目录 1',
      value: 'root-1',
      children: [
        YTreeNode(
          label: '子文件夹 1-1',
          value: 'child-1-1',
          children: [
            YTreeNode(label: '子文件 1-1-1', value: 'leaf-1-1-1'),
            YTreeNode(label: '子文件 1-1-2', value: 'leaf-1-1-2'),
          ],
        ),
        YTreeNode(label: '子文件 1-2', value: 'leaf-1-2'),
      ],
    ),
    YTreeNode(
      label: '根目录 2',
      value: 'root-2',
      children: [
        YTreeNode(label: '子文件 2-1', value: 'leaf-2-1'),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ShowcaseSection(
          title: '基础树形组件 (YTree)',
          demo: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey.withOpacity(0.2)),
            ),
            child: YTree(
              nodes: _nodes,
              onNodeTap: (node) {
                YToast.show(context, message: '选中了: ${node.label}');
              },
            ),
          ),
          codeSnippet: '''
// 定义树形节点数据
final List<YTreeNode> nodes = [
  YTreeNode(
    label: 'Root Node',
    value: 'root',
    children: [
// 基础树形控件：支持层级展示与节点选择
YTree(
  nodes: [
    YTreeNode(
      label: '一级节点',
      value: '1',
      children: [
        YTreeNode(label: '二级节点 1-1', value: '1-1'),
        YTreeNode(label: '二级节点 1-2', value: '1-2'),
      ],
    ),
    YTreeNode(label: '一级节点 (无子节点)', value: '2'),
  ],
  onNodeTap: (node) => print('点击了节点: \${node.label}'),
  onNodeExpand: (node) {
    print('Node expanded: \${node.isExpanded}');
  },
)
''',
          params: const {
            'nodes': 'List<YTreeNode> — 树形节点列表（必填、递归式）',
            'onNodeTap': 'ValueChanged<YTreeNode>? — 节点点击回调',
            'onNodeExpand': 'ValueChanged<YTreeNode>? — 节点展开/收起回调',
            'indent': 'double — 每一层级的缩进量',
          },
        ),
      ],
    );
  }
}
