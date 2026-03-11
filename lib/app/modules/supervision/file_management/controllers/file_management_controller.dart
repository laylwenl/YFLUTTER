import 'package:get/get.dart';

class FileManagementController extends GetxController {
  // 查询参数
  final fileName = ''.obs;
  final officerName = ''.obs;
  final badgeNumber = ''.obs;
  final deviceId = ''.obs;
  final fileCategory = ''.obs; // '', 'video', 'image', 'audio'

  // 文件列表
  final fileList = <FileItem>[].obs;
  final loading = false.obs;
  final currentPage = 1.obs;
  final pageSize = 10;
  final total = 0.obs;
  final finished = false.obs;

  // 批量管理
  final isBatchMode = false.obs;
  final selectedIds = <String>[].obs;

  // 文件类型选项
  final fileTypeOptions = [
    {'label': '全部', 'value': ''},
    {'label': '视频', 'value': 'video'},
    {'label': '图片', 'value': 'image'},
    {'label': '音频', 'value': 'audio'},
  ];

  bool get isAllSelected =>
      fileList.isNotEmpty && selectedIds.length == fileList.length;

  @override
  void onInit() {
    super.onInit();
    fetchFileList();
  }

  // 获取文件列表
  Future<void> fetchFileList({bool isLoadMore = false}) async {
    if (loading.value || (finished.value && isLoadMore)) return;

    loading.value = true;
    try {
      // TODO: 调用API获取文件列表
      final params = {
        'pageNum': currentPage.value,
        'pageSize': pageSize,
        if (fileName.value.isNotEmpty) 'fileName': fileName.value,
        if (officerName.value.isNotEmpty) 'officerName': officerName.value,
        if (badgeNumber.value.isNotEmpty) 'badgeNumber': badgeNumber.value,
        if (deviceId.value.isNotEmpty) 'deviceId': deviceId.value,
        if (fileCategory.value.isNotEmpty) 'fileCategory': fileCategory.value,
      };

      // 模拟数据
      await Future.delayed(const Duration(seconds: 1));
      final newList = <FileItem>[];

      if (isLoadMore) {
        fileList.addAll(newList);
      } else {
        fileList.value = newList;
      }

      finished.value = fileList.length >= total.value;
    } catch (e) {
      Get.snackbar('错误', '获取文件列表失败');
    } finally {
      loading.value = false;
    }
  }

  // 搜索
  void handleSearch() {
    currentPage.value = 1;
    finished.value = false;
    selectedIds.clear();
    exitBatchMode();
    fetchFileList();
  }

  // 重置
  void handleReset() {
    fileName.value = '';
    officerName.value = '';
    badgeNumber.value = '';
    deviceId.value = '';
    fileCategory.value = '';
    currentPage.value = 1;
    finished.value = false;
    selectedIds.clear();
    exitBatchMode();
    fetchFileList();
  }

  // 切换文件类型
  void changeFileType(String type) {
    fileCategory.value = type;
    handleSearch();
  }

  // 切换选中状态
  void toggleSelect(String id) {
    if (selectedIds.contains(id)) {
      selectedIds.remove(id);
    } else {
      selectedIds.add(id);
    }
  }

  // 全选/取消全选
  void toggleSelectAll() {
    if (isAllSelected) {
      selectedIds.clear();
    } else {
      selectedIds.value = fileList.map((f) => f.id).toList();
    }
  }

  // 进入批量模式
  void enterBatchMode() {
    isBatchMode.value = true;
    selectedIds.clear();
  }

  // 退出批量模式
  void exitBatchMode() {
    isBatchMode.value = false;
    selectedIds.clear();
  }

  // 加载更多
  void loadMore() {
    if (!finished.value && !loading.value) {
      currentPage.value++;
      fetchFileList(isLoadMore: true);
    }
  }

  // 预览文件
  Future<void> handlePreview(FileItem item) async {
    // TODO: 实现文件预览
  }

  // 下载文件
  Future<void> handleDownload(FileItem item) async {
    // TODO: 实现文件下载
  }

  // 删除文件
  Future<void> handleDelete(FileItem item) async {
    // TODO: 实现文件删除
  }

  // 批量删除
  Future<void> handleBatchDelete() async {
    if (selectedIds.isEmpty) {
      Get.snackbar('提示', '请选择要删除的文件');
      return;
    }
    // TODO: 实现批量删除
  }
}

class FileItem {
  final String id;
  final String fileName;
  final String officerName;
  final String badgeNumber;
  final String orgName;
  final String deviceId;
  final String fileCategory;
  final String uploadTime;
  final int? fileSize;
  final int? duration;

  FileItem({
    required this.id,
    required this.fileName,
    required this.officerName,
    required this.badgeNumber,
    required this.orgName,
    required this.deviceId,
    required this.fileCategory,
    required this.uploadTime,
    this.fileSize,
    this.duration,
  });
}
