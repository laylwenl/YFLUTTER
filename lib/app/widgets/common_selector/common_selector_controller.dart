import 'package:get/get.dart';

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

    print('CommonSelectorController onInit');
    print('title=$title');
    print('isMultiSelect=$isMultiSelect');
    print('dataList 长度=${dataList.length}');
    print('dataList 内容=$dataList');
    print('selectedIds=$selectedIds');
    print('onLoadData=${onLoadData != null ? "有" : "无"}');

    // 初始化临时选中列表
    tempSelectedIds.value = [...selectedIds];

    // 如果有动态加载回调，则调用它
    if (onLoadData != null) {
      print('调用 _loadData()');
      // 使用 Future.microtask 确保在当前事件循环后执行
      Future.microtask(() => _loadData());
    } else {
      // 否则使用静态数据
      print('使用静态数据');
      filteredList.value = dataList;
    }
    print('filteredList 长度=${filteredList.length}');
  }

  /// 动态加载数据
  Future<void> _loadData() async {
    if (loading.value) {
      print('正在加载中，跳过');
      return;
    }
    loading.value = true;
    print('开始动态加载数据...');
    try {
      final result = await onLoadData!();
      print('onLoadData 返回结果: $result');
      print('结果类型: ${result.runtimeType}');
      print('结果长度: ${result is List ? result.length : "N/A"}');

      if (result is List<Map<String, dynamic>>) {
        dataList = result;
        filteredList.value = dataList;
        print('动态加载完成，数据长度=${dataList.length}');
        print('filteredList 长度=${filteredList.length}');
      } else {
        print('结果类型不匹配，期望 List<Map<String, dynamic>>，实际 ${result.runtimeType}');
      }
    } catch (e) {
      print('动态加载失败: $e');
      print('堆栈跟踪: ${StackTrace.current}');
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
