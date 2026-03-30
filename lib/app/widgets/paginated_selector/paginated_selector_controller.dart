import 'package:get/get.dart';
import '../../core/utils/app_logger.dart';

class PaginatedSelectorController extends GetxController {
  // 参数
  late String title;
  late bool isMultiSelect;
  late List<dynamic> selectedIds;
  late List<dynamic> disabledIds; // 禁用的ID列表
  late Function(String keyword, int pageNum, int pageSize) onSearch; // 搜索回调
  late Function(List<Map<String, dynamic>>) onConfirm;
  late Future<bool> Function(Map<String, dynamic> item)?
  onBeforeSelect; // 选择前的回调，返回false则取消选择

  // 状态
  final searchKeyword = ''.obs;
  final dataList = <Map<String, dynamic>>[].obs;
  final tempSelectedIds = <dynamic>[].obs;
  final loading = false.obs;
  final hasMore = true.obs;

  int currentPageNum = 1;
  final pageSize = 10;

  @override
  void onInit() {
    super.onInit();

    // 获取传入的参数
    final args = Get.arguments as Map<String, dynamic>;
    title = args['title'] ?? '选择';
    isMultiSelect = args['isMultiSelect'] ?? false;
    selectedIds = List<dynamic>.from(args['selectedIds'] ?? []);
    disabledIds = List<dynamic>.from(args['disabledIds'] ?? []); // 获取禁用ID列表
    onSearch = args['onSearch'];
    onConfirm = args['onConfirm'];
    onBeforeSelect = args['onBeforeSelect']; // 获取选择前回调

    // 初始化临时选中列表
    tempSelectedIds.value = [...selectedIds];
  }

  @override
  void onReady() {
    super.onReady();
    // 页面准备好后自动加载第一页数据（空关键词）
    _loadData();
  }

  /// 加载数据
  Future<void> _loadData({bool isLoadMore = false}) async {
    if (loading.value) return;

    loading.value = true;
    try {
      final result = await onSearch(
        searchKeyword.value,
        currentPageNum,
        pageSize,
      );

      if (result is Map<String, dynamic>) {
        final list = result['list'] as List<dynamic>? ?? [];
        final total = result['total'] as int? ?? 0;

        final mappedList = list
            .map((item) => item as Map<String, dynamic>)
            .toList();

        if (isLoadMore) {
          dataList.addAll(mappedList);
        } else {
          dataList.value = mappedList;
        }

        // 判断是否还有更多数据
        hasMore.value = dataList.length < total;

        // 如果还有更多数据，延迟检查是否需要自动加载下一页
        if (hasMore.value) {
          Future.delayed(const Duration(milliseconds: 300), () {
            _checkAndLoadMoreIfNeeded();
          });
        }
      }
    } catch (e, stackTrace) {
      AppLogger.e('加载数据失败: $e', error: e, stackTrace: stackTrace);
    } finally {
      loading.value = false;
    }
  }

  /// 检查是否需要自动加载更多数据（当内容未填满屏幕时）
  void _checkAndLoadMoreIfNeeded() {
    // 如果正在加载或没有更多数据，不处理
    if (loading.value || !hasMore.value) return;

    // 简单策略：如果数据量较少（小于20条），自动加载下一页
    // 这样可以确保至少有足够的数据填满屏幕
    if (dataList.length < 20) {
      currentPageNum++;
      _loadData(isLoadMore: true);
    }
  }

  /// 搜索
  void onSearchChanged(String keyword) {
    searchKeyword.value = keyword.trim();
    currentPageNum = 1;
    hasMore.value = true;
    _loadData();
  }

  /// 加载更多
  Future<void> loadMore() async {
    if (!hasMore.value || loading.value) return;
    currentPageNum++;
    await _loadData(isLoadMore: true);
  }

  void toggleSelection(Map<String, dynamic> item) async {
    final id = item['id'];

    // 如果是禁用项，不允许选择
    if (isDisabled(id)) {
      return;
    }

    // 如果已经选中，直接取消选中，不调用回调
    if (tempSelectedIds.contains(id)) {
      tempSelectedIds.remove(id);
      return;
    }

    // 未选中的情况，如果有选择前回调，先执行
    if (onBeforeSelect != null) {
      final canSelect = await onBeforeSelect!(item);
      if (!canSelect) {
        return;
      }
    }

    // 添加到选中列表
    if (isMultiSelect) {
      tempSelectedIds.add(id);
    } else {
      tempSelectedIds.clear();
      tempSelectedIds.add(id);
    }
  }

  bool isSelected(dynamic id) {
    return tempSelectedIds.contains(id);
  }

  bool isDisabled(dynamic id) {
    return disabledIds.contains(id);
  }

  void handleConfirm() {
    // 返回所有选中的ID（不仅仅是当前页面上的）
    // 这样可以正确处理跨页面的选择状态

    // 获取所有选中ID对应的完整数据
    // 注意：只返回当前dataList中存在的项，其他选中的ID只保留ID
    final selectedItems = <Map<String, dynamic>>[];

    for (final id in tempSelectedIds) {
      // 尝试从当前数据列表中找到完整数据
      final item = dataList.firstWhereOrNull((item) => item['id'] == id);
      if (item != null) {
        selectedItems.add(item);
      } else {
        // 如果当前页面没有这个数据，只返回ID
        // 调用方需要自己处理这种情况
        selectedItems.add({'id': id});
      }
    }

    onConfirm(selectedItems);
    Get.back();
  }

  void handleCancel() {
    Get.back();
  }
}
