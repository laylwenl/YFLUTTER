import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:bruno/bruno.dart';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';
import 'dart:io';
import '../../../../data/models/law_record_model.dart';
import '../../../../data/providers/law_record_provider.dart';

class SupervisionFileManagementController extends GetxController {
  final LawRecordProvider _provider = LawRecordProvider();
  
  // Android 平台通道
  static const platform = MethodChannel('com.example.cloud_coding_archiving/gallery');

  // 查询参数
  final fileName = ''.obs;
  final officerName = ''.obs;
  final badgeNumber = ''.obs;
  final deviceId = ''.obs;
  final fileCategory = ''.obs; // '' | 'video' | 'image' | 'audio'

  // Bruno Selection 筛选配置
  late List<BrnSelectionEntity> filterOptions;

  // 列表数据
  final fileList = <LawRecordItem>[].obs;
  final loading = false.obs;
  final currentPage = 1.obs;
  final pageSize = 10;
  final total = 0.obs;
  final finished = false.obs;

  // 批量管理模式
  final isBatchMode = false.obs;
  final selectedIds = <dynamic>[].obs;
  
  // 下载状态标志
  bool _isDownloading = false;

  // 是否全选
  bool get isAllSelected =>
      fileList.isNotEmpty && selectedIds.length == fileList.length;

  @override
  void onInit() {
    super.onInit();
    _initFilterOptions();
    fetchFileList(false);
  }

  /// 初始化筛选选项
  void _initFilterOptions() {
    filterOptions = [
      // 文件类型筛选
      BrnSelectionEntity(
        key: 'fileCategory',
        value: '',
        title: '文件类型',
        children: [
          BrnSelectionEntity(
            key: '',
            value: '',
            title: '全部',
            isSelected: true,
          ),
          BrnSelectionEntity(
            key: 'video',
            value: 'video',
            title: '视频',
          ),
          BrnSelectionEntity(
            key: 'image',
            value: 'image',
            title: '图片',
          ),
          BrnSelectionEntity(
            key: 'audio',
            value: 'audio',
            title: '音频',
          ),
        ],
      ),
      // 文件名筛选（输入框）
      BrnSelectionEntity(
        key: 'fileName',
        value: '',
        title: '文件名',
        type: 'range',
        children: [],
      ),
      // 执法人员筛选（输入框）
      BrnSelectionEntity(
        key: 'officerName',
        value: '',
        title: '执法人员',
        type: 'range',
        children: [],
      ),
      // 警号筛选（输入框）
      BrnSelectionEntity(
        key: 'badgeNumber',
        value: '',
        title: '警号',
        type: 'range',
        children: [],
      ),
      // 设备ID筛选（输入框）
      BrnSelectionEntity(
        key: 'deviceId',
        value: '',
        title: '设备ID',
        type: 'range',
        children: [],
      ),
    ];
  }

  /// 获取文件列表
  Future<void> fetchFileList(bool isLoadMore) async {
    if (loading.value || (finished.value && isLoadMore)) return;

    loading.value = true;
    try {
      final response = await _provider.getLawRecordPage(
        pageNum: currentPage.value,
        pageSize: pageSize,
        fileName: fileName.value.isEmpty ? null : fileName.value,
        officerName: officerName.value.isEmpty ? null : officerName.value,
        badgeNumber: badgeNumber.value.isEmpty ? null : badgeNumber.value,
        deviceId: deviceId.value.isEmpty ? null : deviceId.value,
        fileCategory: fileCategory.value.isEmpty ? null : fileCategory.value,
      );

      if (isLoadMore) {
        fileList.addAll(response.list);
      } else {
        fileList.value = response.list;
      }

      total.value = response.total;
      finished.value = fileList.length >= total.value;
    } catch (e) {
      Get.snackbar('错误', '获取文件列表失败: $e');
    } finally {
      loading.value = false;
    }
  }

  /// 搜索
  void handleSearch() {
    currentPage.value = 1;
    finished.value = false;
    selectedIds.clear();
    exitBatchMode();
    fetchFileList(false);
  }

  /// 重置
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
    fetchFileList(false);
  }

  /// 切换文件类型
  void changeFileType(String type) {
    fileCategory.value = type;
    handleSearch();
  }

  /// 加载更多
  void loadMore() {
    if (!finished.value && !loading.value) {
      currentPage.value += 1;
      fetchFileList(true);
    }
  }

  /// 切换选中状态
  void toggleSelect(dynamic id) {
    if (selectedIds.contains(id)) {
      selectedIds.remove(id);
    } else {
      selectedIds.add(id);
    }
  }

  /// 全选/取消全选
  void toggleSelectAll() {
    if (isAllSelected) {
      selectedIds.clear();
    } else {
      selectedIds.value = fileList.map((f) => f.id).toList();
    }
  }

  /// 进入批量模式
  void enterBatchMode() {
    isBatchMode.value = true;
    selectedIds.clear();
  }

  /// 退出批量模式
  void exitBatchMode() {
    isBatchMode.value = false;
    selectedIds.clear();
  }

  /// 预览文件
  Future<void> handlePreview(LawRecordItem item) async {
    try {
      Get.showOverlay(
        asyncFunction: () async {
          final urls = await _provider.getLawRecordUrls(item.id);
          
          // 根据文件类型处理预览
          if (item.fileCategory == 'image') {
            // 图片使用内置预览
            Get.to(() => ImagePreviewPage(
              imageUrl: urls.previewUrl,
              fileName: item.fileName,
            ));
          } else if (item.fileCategory == 'video' || item.fileCategory == 'audio') {
            // 视频和音频：下载后用系统播放器打开
            await _downloadAndOpenFile(urls.previewUrl, item.fileName, item.fileCategory);
          }
        },
        loadingWidget: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    } catch (e) {
      Get.snackbar('错误', '获取预览链接失败: $e');
    }
  }

  /// 下载文件并用系统播放器打开
  Future<void> _downloadAndOpenFile(String url, String fileName, String fileType) async {
    try {
      // 显示下载进度
      Get.dialog(
        Material(
          color: Colors.transparent,
          child: Center(
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 20),
                  Text(
                    '正在下载...',
                    style: TextStyle(
                      fontSize: 16,
                      color: Color(0xFF333333),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        barrierDismissible: false,
      );

      // 获取临时目录
      final tempDir = await getTemporaryDirectory();
      final filePath = '${tempDir.path}/$fileName';
      
      // 下载文件
      final dio = Dio();
      await dio.download(url, filePath);
      
      Get.back(); // 关闭下载进度对话框

      // 使用 open_file 打开文件
      final result = await OpenFile.open(filePath);
      
      if (result.type != ResultType.done) {
        Get.snackbar(
          '提示',
          '无法打开文件\n${result.message}\n\n请确保设备上安装了相应的播放器应用',
          duration: const Duration(seconds: 3),
        );
      }
    } catch (e) {
      if (Get.isDialogOpen ?? false) {
        Get.back(); // 确保关闭进度对话框
      }
      Get.snackbar('错误', '下载失败: $e');
    }
  }

  /// 下载文件
  Future<void> handleDownload(LawRecordItem item) async {
    // 防止重复点击
    if (_isDownloading) {
      Get.snackbar('提示', '正在下载中，请稍候...');
      return;
    }
    
    _isDownloading = true;
    bool dialogOpened = false;
    
    try {
      // 使用 showDialog 而不是 Get.dialog，这样更容易控制
      showDialog(
        context: Get.context!,
        barrierDismissible: false,
        builder: (context) => Material(
          color: Colors.transparent,
          child: Center(
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 20),
                  Text(
                    '正在下载...',
                    style: TextStyle(
                      fontSize: 16,
                      color: Color(0xFF333333),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      dialogOpened = true;

      final urls = await _provider.getLawRecordUrls(item.id);
      String message = '';
      bool success = false;
      
      try {
        if (item.fileCategory == 'image' || item.fileCategory == 'video') {
          // 图片和视频：保存到相册
          await _saveToGallery(urls.downloadUrl, item.fileName, item.fileCategory);
          message = '${item.fileCategory == 'image' ? '图片' : '视频'}已保存到相册';
          success = true;
        } else {
          // 音频：保存到自定义目录
          await _saveAudio(urls.downloadUrl, item.fileName);
          message = '文件已保存到: /Download/执法音频/${item.fileName}';
          success = true;
        }
      } catch (e) {
        message = '$e';
        success = false;
      }
      
      // 关闭对话框
      if (dialogOpened) {
        Navigator.of(Get.context!).pop();
        dialogOpened = false;
      }
      
      // 等待对话框完全关闭后再显示 snackbar
      await Future.delayed(const Duration(milliseconds: 300));
      
      // 显示结果
      if (success) {
        Get.snackbar(
          '下载成功',
          message,
          duration: const Duration(seconds: 3),
        );
      } else {
        Get.snackbar(
          '下载失败',
          message,
          duration: const Duration(seconds: 3),
        );
      }
    } catch (e) {
      // 关闭对话框
      if (dialogOpened) {
        try {
          Navigator.of(Get.context!).pop();
        } catch (e) {
          // 忽略
        }
      }
      
      // 等待对话框完全关闭后再显示 snackbar
      await Future.delayed(const Duration(milliseconds: 300));
      
      Get.snackbar('下载失败', '$e', duration: const Duration(seconds: 3));
    } finally {
      // 重置下载状态
      _isDownloading = false;
    }
  }

  /// 保存图片或视频到相册
  Future<void> _saveToGallery(String url, String fileName, String fileType) async {
    Directory? directory;
    
    if (Platform.isAndroid) {
      // Android: 保存到 Pictures 目录（系统相册会自动扫描）
      if (fileType == 'image') {
        directory = Directory('/storage/emulated/0/Pictures');
      } else {
        directory = Directory('/storage/emulated/0/Movies');
      }
    } else if (Platform.isIOS) {
      // iOS: 使用应用文档目录
      directory = await getApplicationDocumentsDirectory();
      directory = Directory('${directory.path}/执法${fileType == 'image' ? '图片' : '视频'}');
    }
    
    if (directory == null) {
      throw '无法获取存储目录';
    }
    
    // 创建目录（如果不存在）
    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }
    
    final filePath = '${directory.path}/$fileName';
    
    // 下载文件
    final dio = Dio();
    await dio.download(url, filePath);
    
    // 通知系统扫描新文件
    if (Platform.isAndroid) {
      await _notifyMediaStore(filePath);
    }
  }

  /// 通知 Android MediaStore 扫描新文件
  Future<void> _notifyMediaStore(String filePath) async {
    try {
      await platform.invokeMethod('scanFile', {'path': filePath});
    } catch (e) {
      // 通知失败不影响下载成功
    }
  }

  /// 保存音频到自定义目录
  Future<void> _saveAudio(String url, String fileName) async {
    Directory? directory;
    
    if (Platform.isAndroid) {
      // Android: 保存到 Download 目录
      directory = Directory('/storage/emulated/0/Download/执法音频');
    } else if (Platform.isIOS) {
      // iOS: 使用应用文档目录
      directory = await getApplicationDocumentsDirectory();
      directory = Directory('${directory.path}/执法音频');
    }
    
    if (directory == null) {
      throw '无法获取存储目录';
    }
    
    // 创建目录（如果不存在）
    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }
    
    final filePath = '${directory.path}/$fileName';
    
    // 下载文件
    final dio = Dio();
    await dio.download(url, filePath);
  }

  /// 删除单个文件
  Future<void> handleDelete(LawRecordItem item) async {
    BrnDialogManager.showConfirmDialog(
      Get.context!,
      title: '确认删除',
      message: '确定要删除该文件吗？',
      cancel: '取消',
      confirm: '删除',
      onConfirm: () async {
        Get.back();
        try {
          Get.showOverlay(
            asyncFunction: () async {
              await _provider.deleteLawRecord(item.id);
              Get.snackbar('成功', '删除成功');

              // 重新加载列表
              currentPage.value = 1;
              finished.value = false;
              await fetchFileList(false);
            },
            loadingWidget: const Center(
              child: CircularProgressIndicator(),
            ),
          );
        } catch (e) {
          Get.snackbar('错误', '删除失败: $e');
        }
      },
      onCancel: () {
        Get.back();
      },
    );
  }

  /// 批量删除
  Future<void> handleBatchDelete() async {
    if (selectedIds.isEmpty) {
      Get.snackbar('提示', '请选择要删除的文件');
      return;
    }

    BrnDialogManager.showConfirmDialog(
      Get.context!,
      title: '批量删除确认',
      message: '确定要删除选中的 ${selectedIds.length} 个文件吗？',
      cancel: '取消',
      confirm: '删除',
      onConfirm: () async {
        Get.back();
        try {
          Get.showOverlay(
            asyncFunction: () async {
              await _provider.batchDeleteLawRecord(selectedIds.toList());
              Get.snackbar('成功', '批量删除成功');

              exitBatchMode();

              // 重新加载列表
              currentPage.value = 1;
              finished.value = false;
              await fetchFileList(false);
            },
            loadingWidget: const Center(
              child: CircularProgressIndicator(),
            ),
          );
        } catch (e) {
          Get.snackbar('错误', '批量删除失败: $e');
        }
      },
      onCancel: () {
        Get.back();
      },
    );
  }

  /// 获取文件图标
  String getFileIconClass(String type) {
    switch (type) {
      case 'video':
        return 'video';
      case 'image':
        return 'image';
      case 'audio':
        return 'audio';
      default:
        return 'image';
    }
  }
}

// ==================== 预览页面 ====================

/// 图片预览页面
class ImagePreviewPage extends StatelessWidget {
  final String imageUrl;
  final String fileName;

  const ImagePreviewPage({
    super.key,
    required this.imageUrl,
    required this.fileName,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text(
          fileName,
          style: const TextStyle(color: Colors.white),
        ),
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.download, color: Colors.white),
            onPressed: () {
              Get.snackbar('提示', '下载功能开发中');
            },
          ),
        ],
      ),
      body: Center(
        child: InteractiveViewer(
          minScale: 0.5,
          maxScale: 4.0,
          child: Image.network(
            imageUrl,
            fit: BoxFit.contain,
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return Center(
                child: CircularProgressIndicator(
                  color: Colors.white,
                  value: loadingProgress.expectedTotalBytes != null
                      ? loadingProgress.cumulativeBytesLoaded /
                          loadingProgress.expectedTotalBytes!
                      : null,
                ),
              );
            },
            errorBuilder: (context, error, stackTrace) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error_outline, color: Colors.white, size: 64),
                    SizedBox(height: 16),
                    Text(
                      '图片加载失败',
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
