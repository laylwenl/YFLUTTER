import 'package:flutter/material.dart';
import '../../core/styles/y_design_tokens.dart';

/// YTree 节点数据模型
class YTreeNode {
  final String label;
  final String value;
  final List<YTreeNode>? children;
  final bool isExpandable;
  bool isExpanded;
  bool isSelected;

  YTreeNode({
    required this.label,
    required this.value,
    this.children,
    this.isExpandable = true,
    this.isExpanded = false,
    this.isSelected = false,
  });
}

/// Y-Design 树形组件
class YTree extends StatefulWidget {
  const YTree({
    required this.nodes,
    super.key,
    this.onNodeTap,
    this.onNodeExpand,
    this.showLine = true,
    this.indent = 24.0,
  });

  final List<YTreeNode> nodes;
  final ValueChanged<YTreeNode>? onNodeTap;
  final ValueChanged<YTreeNode>? onNodeExpand;
  final bool showLine;
  final double indent;

  @override
  State<YTree> createState() => _YTreeState();
}

class _YTreeState extends State<YTree> {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: widget.nodes.map((node) => _buildNode(node, 0)).toList(),
    );
  }

  Widget _buildNode(YTreeNode node, int level) {
    final hasChildren = node.children != null && node.children!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () {
            setState(() {
              node.isSelected = !node.isSelected;
            });
            widget.onNodeTap?.call(node);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
            decoration: BoxDecoration(
              color: node.isSelected ? YDesignTokens.primaryLight.withOpacity(0.5) : Colors.transparent,
              borderRadius: BorderRadius.circular(YDesignTokens.radiusS),
            ),
            child: Row(
              children: [
                SizedBox(width: level * widget.indent),
                if (hasChildren)
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        node.isExpanded = !node.isExpanded;
                      });
                      widget.onNodeExpand?.call(node);
                    },
                    child: Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Icon(
                        node.isExpanded ? Icons.arrow_drop_down_rounded : Icons.arrow_right_rounded,
                        color: YDesignTokens.textSecondary,
                        size: 24,
                      ),
                    ),
                  )
                else
                  const SizedBox(width: 32),
                Icon(
                  hasChildren ? Icons.folder_open_rounded : Icons.insert_drive_file_outlined,
                  size: 18,
                  color: hasChildren ? YDesignTokens.primary : YDesignTokens.textPlaceholder,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    node.label,
                    style: TextStyle(
                      fontSize: 14,
                      color: node.isSelected ? YDesignTokens.primary : YDesignTokens.textBody,
                      fontWeight: node.isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (hasChildren && node.isExpanded)
          ...node.children!.map((child) => _buildNode(child, level + 1)).toList(),
      ],
    );
  }
}
