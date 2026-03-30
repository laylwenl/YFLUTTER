import 'package:get/get.dart';
import '../../core/utils/app_logger.dart';

class CommonSelectorController extends GetxController {
  // 参数
  late String title;
  late bool isMultiSelect;
  late bool showSearch; // 是否显示搜索框
  late List<Map<String, dynamic>> dataList;
  late List<dynamic> selectedIds;
  late Function(List<Map<String, dynamic>>) onConfirm;
  late Function? onLoadData; // 动态加载数据的回调

  // 状态
  final searchKeyword = ''.obs;
  final filteredList = <Map<String, dynamic>>[].obs;
  final tempSelectedIds = <dynamic>[].obs;
  final loading = false.obs;

  @override
  void onInit() {
    super.onInit();

    // 获取传入的参数
    final args = Get.arguments as Map<String, dynamic>;
    title = args['title'] ?? '选择';
    isMultiSelect = args['isMultiSelect'] ?? false;
    showSearch = args['showSearch'] ?? true; // 默认显示搜索框
    dataList = List<Map<String, dynamic>>.from(args['dataList'] ?? []);
    selectedIds = List<dynamic>.from(args['selectedIds'] ?? []);
    onConfirm = args['onConfirm'];
    onLoadData = args['onLoadData']; // 获取动态加载回调

    // 初始化临时选中列表
    tempSelectedIds.value = [...selectedIds];

    // 如果有动态加载回调，则调用它
    if (onLoadData != null) {
      // 使用 Future.microtask 确保在当前事件循环后执行
      Future.microtask(() => _loadData());
    } else {
      // 否则使用静态数据
      filteredList.value = dataList;
    }
  }

  /// 动态加载数据
  Future<void> _loadData() async {
    if (loading.value) {
      return;
    }
    loading.value = true;
    try {
      final result = await onLoadData!();

      if (result is List<Map<String, dynamic>>) {
        dataList = result;
        filteredList.value = dataList;
      } else {}
    } catch (e, stackTrace) {
      AppLogger.e('动态加载失败: $e', error: e, stackTrace: stackTrace);
    } finally {
      loading.value = false;
    }
  }

  void onSearchChanged(String keyword) {
    searchKeyword.value = keyword.trim();
    if (searchKeyword.value.isEmpty) {
      filteredList.value = dataList;
    } else {
      filteredList.value = dataList
          .where(
            (item) => (item['name'] ?? '').toString().toLowerCase().contains(
              searchKeyword.value.toLowerCase(),
            ),
          )
          .toList();
    }
  }

  void toggleSelection(Map<String, dynamic> item) {
    final id = item['id'];

    if (isMultiSelect) {
      // 多选模式：可以取消选择
      if (tempSelectedIds.contains(id)) {
        tempSelectedIds.remove(id);
      } else {
        tempSelectedIds.add(id);
      }
    } else {
      // 单选模式：直接选中，不取消
      tempSelectedIds.value = [id];
    }
  }

  bool isSelected(dynamic id) {
    return tempSelectedIds.contains(id);
  }

  void handleConfirm() async {
    // 获取选中的完整数据
    final selectedItems = dataList
        .where((item) => tempSelectedIds.contains(item['id']))
        .toList();

    // 回调（支持异步）
    await onConfirm(selectedItems);

    // 返回
    Get.back();
  }

  void handleCancel() {
    Get.back();
  }
}
