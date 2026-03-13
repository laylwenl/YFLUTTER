import 'package:get/get.dart';

class CommonSelectorController extends GetxController {
  // 参数
  late String title;
  late bool isMultiSelect;
  late bool showSearch; // 是否显示搜索框
  late List<Map<String, dynamic>> dataList;
  late List<dynamic> selectedIds;
  late Function(List<Map<String, dynamic>>) onConfirm;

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

    // 初始化临时选中列表
    tempSelectedIds.value = [...selectedIds];

    // 初始化过滤列表
    filteredList.value = dataList;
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
    print('toggleSelection 被调用: id=$id, isMultiSelect=$isMultiSelect');
    print('当前选中: ${tempSelectedIds.value}');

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

    // 回调
    onConfirm(selectedItems);

    // 返回
    Get.back();
  }

  void handleCancel() {
    Get.back();
  }
}
