import 'package:get/get.dart';

class PaginatedSelectorController extends GetxController {
  // 参数
  late String title;
  late bool isMultiSelect;
  late List<dynamic> selectedIds;
  late Function(String keyword, int pageNum, int pageSize) onSearch; // 搜索回调
  late Function(List<Map<String, dynamic>>) onConfirm;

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
    onSearch = args['onSearch'];
    onConfirm = args['onConfirm'];

    print('PaginatedSelectorController onInit');
    print('title=$title');
    print('isMultiSelect=$isMultiSelect');
    print('selectedIds=$selectedIds');

    // 初始化临时选中列表
    tempSelectedIds.value = [...selectedIds];

    // 不在初始化时加载数据，只有用户搜索时才加载
  }

  /// 加载数据
  Future<void> _loadData({bool isLoadMore = false}) async {
    if (loading.value) return;

    loading.value = true;
    try {
      print('加载数据: keyword=${searchKeyword.value}, pageNum=$currentPageNum');

      final result = await onSearch(
        searchKeyword.value,
        currentPageNum,
        pageSize,
      );

      print('搜索结果: $result');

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

        print('数据加载完成: 当前长度=${dataList.length}, 总数=$total, 还有更多=$hasMore');
      }
    } catch (e) {
      print('加载数据失败: $e');
    } finally {
      loading.value = false;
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

  void toggleSelection(Map<String, dynamic> item) {
    final id = item['id'];
    print('toggleSelection 被调用: id=$id, isMultiSelect=$isMultiSelect');

    if (isMultiSelect) {
      if (tempSelectedIds.contains(id)) {
        tempSelectedIds.remove(id);
      } else {
        tempSelectedIds.add(id);
      }
    } else {
      tempSelectedIds.value = [id];
    }

    print('更新后选中: ${tempSelectedIds.value}');
  }

  bool isSelected(dynamic id) {
    return tempSelectedIds.contains(id);
  }

  void handleConfirm() {
    // 获取选中的完整数据
    final selectedItems = dataList
        .where((item) => tempSelectedIds.contains(item['id']))
        .toList();

    print('确认选择: ${selectedItems.length} 项');
    onConfirm(selectedItems);
    Get.back();
  }

  void handleCancel() {
    Get.back();
  }
}
