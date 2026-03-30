import 'dart:async';
import 'package:flutter_fancy_tree_view/flutter_fancy_tree_view.dart';
import 'package:get/get.dart';

/// 树节点数据模型
class TreeNodeData {

  TreeNodeData({
    required this.id,
    required this.name,
    this.children = const [],
    this.parent,
  });

  /// 从 Map 创建树节点
  factory TreeNodeData.fromMap(
    Map<String, dynamic> map, {
    TreeNodeData? parent,
  }) {
    final children =
        (map['children'] as List<dynamic>?)
            ?.map(
              (child) => TreeNodeData.fromMap(
                child as Map<String, dynamic>,
                parent: null, // 先创建节点，稍后设置 parent
              ),
            )
            .toList() ??
        [];

    final node = TreeNodeData(
      id: map['id'],
      name: map['name'] ?? '',
      children: children,
      parent: parent,
    );

    // 设置子节点的 parent
    for (var child in children) {
      child = TreeNodeData(
        id: child.id,
        name: child.name,
        children: child.children,
        parent: node,
      );
    }

    return node;
  }
  final dynamic id;
  final String name;
  final List<TreeNodeData> children;
  final TreeNodeData? parent;

  /// 转换为 Map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      if (children.isNotEmpty)
        'children': children.map((e) => e.toMap()).toList(),
    };
  }
}

class TreeSelectorController extends GetxController {
  // 参数
  late String title;
  late bool isMultiSelect;
  late bool showSearch;
  late bool cascadeSelect; // 是否级联选择（选中父级时自动选中所有子级）
  late bool expandAll; // 是否默认展开所有节点
  late List<TreeNodeData> treeData;
  late List<dynamic> selectedIds;
  late Function(List<Map<String, dynamic>>) onConfirm;
  late Function? onLoadData;

  // 树控制器
  late TreeController<TreeNodeData> treeController;

  // 状态
  final searchKeyword = ''.obs;
  final filteredRoots = <TreeNodeData>[].obs;
  final tempSelectedIds = <dynamic>[].obs;
  final loading = false.obs;
  final expandedNodeIds = <dynamic>{}.obs;

  // 防抖定时器
  Timer? _debounceTimer;

  @override
  void onInit() {
    super.onInit();

    // 获取传入的参数
    final args = Get.arguments as Map<String, dynamic>;
    title = args['title'] ?? '选择';
    isMultiSelect = args['isMultiSelect'] ?? false;
    showSearch = args['showSearch'] ?? true;
    cascadeSelect = args['cascadeSelect'] ?? false; // 默认不级联
    expandAll = args['expandAll'] ?? true; // 默认展开所有节点
    selectedIds = List<dynamic>.from(args['selectedIds'] ?? []);
    onConfirm = args['onConfirm'];
    onLoadData = args['onLoadData'];

    // 处理树数据
    final rawTreeData = args['treeData'] as List<dynamic>?;
    if (rawTreeData != null) {
      treeData = rawTreeData
          .map((item) => TreeNodeData.fromMap(item as Map<String, dynamic>))
          .toList();
    } else {
      treeData = [];
    }

    // 初始化临时选中列表
    tempSelectedIds.value = [...selectedIds];

    // 初始化树控制器
    _initTreeController();

    // 如果有动态加载回调，则调用它
    if (onLoadData != null) {
      Future.microtask(() => _loadData());
    } else {
      filteredRoots.value = treeData;
      // 默认展开所有节点
      if (expandAll) {
        _expandAllNodes();
      }
    }
  }

  void _initTreeController() {
    treeController = TreeController<TreeNodeData>(
      roots: filteredRoots,
      childrenProvider: (node) => node.children,
      parentProvider: (node) => node.parent,
    );
  }

  /// 展开所有节点
  void _expandAllNodes() {
    _expandNodesRecursively(treeData);
  }

  /// 递归展开节点
  void _expandNodesRecursively(List<TreeNodeData> nodes) {
    for (var node in nodes) {
      if (node.children.isNotEmpty) {
        expandedNodeIds.add(node.id);
        treeController.expand(node);
        _expandNodesRecursively(node.children);
      }
    }
  }

  /// 动态加载数据
  Future<void> _loadData() async {
    if (loading.value) return;
    loading.value = true;

    try {
      final result = await onLoadData!();
      if (result is List) {
        treeData = result
            .map((item) => TreeNodeData.fromMap(item as Map<String, dynamic>))
            .toList();
        filteredRoots.value = treeData;
        _initTreeController();

        // 默认展开所有节点
        if (expandAll) {
          _expandAllNodes();
        }
      }
    } catch (e) {
      Get.snackbar('错误', '加载数据失败: $e');
    } finally {
      loading.value = false;
    }
  }

  /// 搜索处理（带防抖）
  void onSearchChanged(String keyword) {
    // 取消之前的定时器
    _debounceTimer?.cancel();

    // 设置新的定时器
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      _performSearch(keyword);
    });
  }

  /// 执行搜索
  void _performSearch(String keyword) {
    searchKeyword.value = keyword.trim();

    if (searchKeyword.value.isEmpty) {
      filteredRoots.value = treeData;
      // 恢复默认展开状态
      if (expandAll) {
        expandedNodeIds.clear();
        _expandAllNodes();
      }
    } else {
      // 搜索并展开匹配的节点
      final matchedNodes = <TreeNodeData>[];
      _searchNodes(treeData, searchKeyword.value.toLowerCase(), matchedNodes);
      filteredRoots.value = matchedNodes;

      // 清空之前的展开状态
      expandedNodeIds.clear();

      // 自动展开所有匹配节点的父节点
      for (var node in matchedNodes) {
        _expandAncestors(node);
        // 如果节点有子节点，也展开它
        if (node.children.isNotEmpty) {
          expandedNodeIds.add(node.id);
          treeController.expand(node);
        }
      }
    }

    _initTreeController();
  }

  /// 递归搜索节点
  void _searchNodes(
    List<TreeNodeData> nodes,
    String keyword,
    List<TreeNodeData> result,
  ) {
    for (var node in nodes) {
      final hasMatch = node.name.toLowerCase().contains(keyword);
      final childMatches = <TreeNodeData>[];

      if (node.children.isNotEmpty) {
        _searchNodes(node.children, keyword, childMatches);
      }

      if (hasMatch || childMatches.isNotEmpty) {
        result.add(
          TreeNodeData(
            id: node.id,
            name: node.name,
            children: childMatches,
            parent: node.parent,
          ),
        );
      }
    }
  }

  /// 展开祖先节点
  void _expandAncestors(TreeNodeData node) {
    TreeNodeData? current = node.parent;
    while (current != null) {
      expandedNodeIds.add(current.id);
      treeController.expand(current);
      current = current.parent;
    }
  }

  /// 切换节点展开/折叠
  void toggleExpansion(TreeNodeData node) {
    if (expandedNodeIds.contains(node.id)) {
      expandedNodeIds.remove(node.id);
      treeController.collapse(node);
    } else {
      expandedNodeIds.add(node.id);
      treeController.expand(node);
    }
  }

  /// 切换选择
  void toggleSelection(TreeNodeData node) {
    final id = node.id;

    if (isMultiSelect) {
      if (tempSelectedIds.contains(id)) {
        // 取消选中
        tempSelectedIds.remove(id);

        // 如果启用级联选择，取消选中所有子节点
        if (cascadeSelect) {
          _deselectAllChildren(node);
        }
      } else {
        // 选中
        tempSelectedIds.add(id);

        // 如果启用级联选择，选中所有子节点
        if (cascadeSelect) {
          _selectAllChildren(node);
        }
      }
    } else {
      tempSelectedIds.value = [id];
    }
  }

  /// 递归选中所有子节点
  void _selectAllChildren(TreeNodeData node) {
    for (var child in node.children) {
      if (!tempSelectedIds.contains(child.id)) {
        tempSelectedIds.add(child.id);
      }
      if (child.children.isNotEmpty) {
        _selectAllChildren(child);
      }
    }
  }

  /// 递归取消选中所有子节点
  void _deselectAllChildren(TreeNodeData node) {
    for (var child in node.children) {
      tempSelectedIds.remove(child.id);
      if (child.children.isNotEmpty) {
        _deselectAllChildren(child);
      }
    }
  }

  /// 判断是否选中
  bool isSelected(dynamic id) {
    return tempSelectedIds.contains(id);
  }

  /// 判断节点的选中状态（用于级联选择时显示半选状态）
  /// 返回值：0=未选中，1=部分选中，2=全选
  int getNodeSelectState(TreeNodeData node) {
    if (!cascadeSelect || node.children.isEmpty) {
      return isSelected(node.id) ? 2 : 0;
    }

    final isNodeSelected = isSelected(node.id);
    final selectedChildrenCount = _countSelectedChildren(node);
    final totalChildrenCount = _countAllChildren(node);

    if (isNodeSelected && selectedChildrenCount == totalChildrenCount) {
      return 2; // 全选
    } else if (selectedChildrenCount > 0) {
      return 1; // 部分选中
    } else {
      return 0; // 未选中
    }
  }

  /// 统计选中的子节点数量
  int _countSelectedChildren(TreeNodeData node) {
    int count = 0;
    for (var child in node.children) {
      if (isSelected(child.id)) {
        count++;
      }
      if (child.children.isNotEmpty) {
        count += _countSelectedChildren(child);
      }
    }
    return count;
  }

  /// 统计所有子节点数量
  int _countAllChildren(TreeNodeData node) {
    int count = node.children.length;
    for (var child in node.children) {
      if (child.children.isNotEmpty) {
        count += _countAllChildren(child);
      }
    }
    return count;
  }

  /// 确认选择
  void handleConfirm() async {
    // 收集所有选中的节点数据
    final selectedItems = <Map<String, dynamic>>[];
    _collectSelectedNodes(treeData, selectedItems);

    // 回调
    await onConfirm(selectedItems);

    // 返回
    Get.back();
  }

  /// 递归收集选中的节点
  void _collectSelectedNodes(
    List<TreeNodeData> nodes,
    List<Map<String, dynamic>> result,
  ) {
    for (var node in nodes) {
      if (tempSelectedIds.contains(node.id)) {
        result.add(node.toMap());
      }
      if (node.children.isNotEmpty) {
        _collectSelectedNodes(node.children, result);
      }
    }
  }

  @override
  void onClose() {
    _debounceTimer?.cancel();
    treeController.dispose();
    super.onClose();
  }
}
