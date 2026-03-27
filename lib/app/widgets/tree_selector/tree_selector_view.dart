import 'package:flutter/material.dart';
import 'package:flutter_fancy_tree_view/flutter_fancy_tree_view.dart';
import 'package:get/get.dart';
import '../../core/constants/app_constants.dart';
import '../index.dart';
import 'tree_selector_controller.dart';

class TreeSelectorView extends GetView<TreeSelectorController> {
  const TreeSelectorView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBar(
        title: controller.title,
        actions: [
          TextButton(
            onPressed: () => controller.handleConfirm(),
            style: TextButton.styleFrom(
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text(
              '确认',
              style: TextStyle(color: Color(0xFF3C9CFF), fontSize: 16),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppConstants.spacingMedium),
        child: Column(
          children: [
            // 搜索框 - 可配置显示
            if (controller.showSearch)
              Padding(
                padding: const EdgeInsets.only(
                  bottom: AppConstants.spacingMedium,
                ),
                child: CommonSearchBar(
                  hintText: '请输入名称搜索',
                  backgroundColor: Colors.white,
                  actionBackgroundColor: const Color(0xFF3C9CFF),
                  actionTextColor: Colors.white,
                  iconColor: const Color(0xFF999999),
                  textColor: const Color(0xFF333333),
                  hintTextColor: const Color(0xFF999999),
                  enableAutoSearch: true, // 启用自动搜索
                  debounceMilliseconds: 500, // 防抖延迟 500ms
                  onSearch: controller.onSearchChanged,
                ),
              ),
            // 树形列表
            Expanded(
              child: Obx(() {
                if (controller.loading.value) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (controller.filteredRoots.isEmpty) {
                  return const Center(
                    child: Text(
                      '暂无数据',
                      style: TextStyle(color: Color(0xFF999999), fontSize: 14),
                    ),
                  );
                }

                return Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(
                      AppConstants.radiusSmall,
                    ),
                  ),
                  child: AnimatedTreeView<TreeNodeData>(
                    treeController: controller.treeController,
                    nodeBuilder: (context, entry) {
                      return _buildTreeNode(entry);
                    },
                    padding: const EdgeInsets.all(8),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTreeNode(TreeEntry<TreeNodeData> entry) {
    final node = entry.node;
    final hasChildren = node.children.isNotEmpty;

    return Obx(() {
      final selectState = controller.getNodeSelectState(node);
      final isExpanded = controller.expandedNodeIds.contains(node.id);

      return InkWell(
        onTap: () => controller.toggleSelection(node),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppConstants.spacingSmall,
            vertical: 8,
          ),
          child: Row(
            children: [
              // 缩进
              SizedBox(width: entry.level * 20.0),

              // 展开/折叠图标
              if (hasChildren)
                GestureDetector(
                  onTap: () => controller.toggleExpansion(node),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    child: Icon(
                      isExpanded
                          ? Icons.keyboard_arrow_down
                          : Icons.keyboard_arrow_right,
                      size: 20,
                      color: const Color(0xFF666666),
                    ),
                  ),
                )
              else
                const SizedBox(width: 28),

              // 节点名称
              Expanded(
                child: Text(
                  node.name,
                  style: TextStyle(
                    fontSize: 16,
                    color: selectState > 0
                        ? const Color(0xFF3C9CFF)
                        : const Color(0xFF333333),
                    fontWeight: selectState > 0
                        ? FontWeight.w600
                        : FontWeight.normal,
                  ),
                ),
              ),

              // 选择指示器
              _buildSelectIndicator(selectState),
            ],
          ),
        ),
      );
    });
  }

  /// 构建选择指示器（支持半选状态）
  Widget _buildSelectIndicator(int selectState) {
    if (controller.isMultiSelect) {
      // 多选模式：方形复选框
      return Container(
        width: 20,
        height: 20,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: selectState > 0
                ? const Color(0xFF3C9CFF)
                : const Color(0xFFCCCCCC),
            width: 2,
          ),
          color: selectState > 0 ? const Color(0xFF3C9CFF) : Colors.transparent,
        ),
        child: selectState == 2
            ? const Icon(Icons.check, size: 14, color: Colors.white)
            : selectState == 1
            ? const Icon(Icons.remove, size: 14, color: Colors.white)
            : null,
      );
    } else {
      // 单选模式：圆形单选框
      return Container(
        width: 20,
        height: 20,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: selectState > 0
                ? const Color(0xFF3C9CFF)
                : const Color(0xFFCCCCCC),
            width: 2,
          ),
          color: selectState > 0 ? const Color(0xFF3C9CFF) : Colors.transparent,
        ),
        child: selectState > 0
            ? const Icon(Icons.circle, size: 10, color: Colors.white)
            : null,
      );
    }
  }
}
