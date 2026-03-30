import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:bruno/bruno.dart';
import '../../../../data/models/enforcement_file.dart';
import '../../../../services/file_storage_service.dart';
import '../../../../services/file_upload_service.dart';
import '../../../../core/utils/toast_util.dart';
import '../../../../widgets/index.dart';
import '../../../../core/utils/app_logger.dart';

/// 执法文件（用于显示）
class EnforcementFileDisplay {
  final String id;
  final FileType type;
  final String fileName;
  final int fileSize;
  final int? duration;
  final String createTime;
  final bool uploaded;

  EnforcementFileDisplay({
    required this.id,
    required this.type,
    required this.fileName,
    required this.fileSize,
    this.duration,
    required this.createTime,
    this.uploaded = false,
  });

  /// 从 EnforcementFile 转换
  factory EnforcementFileDisplay.fromEnforcementFile(EnforcementFile file) {
    return EnforcementFileDisplay(
      id: file.id,
      type: file.type,
      fileName: file.fileName,
      fileSize: file.fileSize,
      duration: file.duration,
      createTime: file.createTime.toString().split('.')[0], // 格式化时间
      uploaded: file.uploaded,
    );
  }
}

class SupervisionEnforcementRecordsController extends GetxController {
  late FileStorageService fileStorageService;
  late FileUploadService fileUploadService;

  // 统计信息
  final totalCount = 0.obs;
  final photoCount = 0.obs;
  final videoCount = 0.obs;
  final audioCount = 0.obs;

  // 筛选
  final currentFilter = 'all'.obs; // 'all' | 'photo' | 'video' | 'audio'

  // 文件列表
  final files = <EnforcementFileDisplay>[].obs;
  final loading = false.obs;

  // 批量管理模式
  final isBatchMode = false.obs;
  final selectedFiles = <String>{}.obs;

  // 上传状态标志
  bool _isUploading = false;

  // 是否全选
  bool get isAllSelected =>
      filteredFiles.isNotEmpty && selectedFiles.length == filteredFiles.length;

  // 筛选后的文件列表
  List<EnforcementFileDisplay> get filteredFiles {
    if (currentFilter.value == 'all') {
      return files;
    }
    final type = _getFileType(currentFilter.value);
    return files.where((f) => f.type == type).toList();
  }

  @override
  void onInit() {
    super.onInit();
    _initializeService();
  }

  /// 初始化服务并加载数据
  Future<void> _initializeService() async {
    try {
      fileStorageService = Get.find<FileStorageService>();
    } catch (e, stackTrace) {
      // 如果服务不存在，创建一个新的并初始化
      fileStorageService = FileStorageService();
      await fileStorageService.onInit();
    }

    try {
      fileUploadService = Get.find<FileUploadService>();
    } catch (e, stackTrace) {
      // 如果服务不存在，创建一个新的
      fileUploadService = FileUploadService();
    }

    // 服务已完全初始化，加载文件
    loadFiles();
  }

  /// 加载文件列表（从本地存储读取）
  void loadFiles() {
    try {
      loading.value = true;

      // 从文件存储服务获取所有文件
      final allFiles = fileStorageService.getAllFiles();

      // 转换为显示用的格式
      files.value = allFiles
          .map((f) => EnforcementFileDisplay.fromEnforcementFile(f))
          .toList();

      updateStatistics();
    } catch (e, stackTrace) {
      Get.snackbar('错误', '加载文件列表失败: $e');
    } finally {
      loading.value = false;
    }
  }

  /// 更新统计信息
  void updateStatistics() {
    totalCount.value = files.length;
    photoCount.value = files.where((f) => f.type == FileType.photo).length;
    videoCount.value = files.where((f) => f.type == FileType.video).length;
    audioCount.value = files.where((f) => f.type == FileType.audio).length;
  }

  /// 切换筛选
  void changeFilter(String filter) {
    currentFilter.value = filter;
  }

  /// 切换选中状态
  void toggleSelect(String fileId) {
    if (selectedFiles.contains(fileId)) {
      selectedFiles.remove(fileId);
    } else {
      selectedFiles.add(fileId);
    }
  }

  /// 全选/取消全选
  void toggleSelectAll() {
    if (isAllSelected) {
      selectedFiles.clear();
    } else {
      selectedFiles.assignAll(filteredFiles.map((f) => f.id).toSet());
    }
  }

  /// 进入批量模式
  void enterBatchMode() {
    isBatchMode.value = true;
    selectedFiles.clear();
  }

  /// 退出批量模式
  void exitBatchMode() {
    isBatchMode.value = false;
    selectedFiles.clear();
  }

  /// 上传文件
  Future<void> uploadFile(EnforcementFileDisplay file) async {
    // 防止重复上传
    if (_isUploading) {
      ToastUtil.warning('请等待当前上传完成');
      return;
    }

    _isUploading = true;
    bool dialogOpened = false;

    try {
      // 显示加载对话框 - 使用 showDialog 而不是 Get.dialog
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
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text(
                    '上传中...',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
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

      // 从存储中获取原始文件记录
      final allFiles = fileStorageService.getAllFiles();
      final originalFile = allFiles.firstWhere((f) => f.id == file.id);

      // 调用真实的上传服务
      final result = await fileUploadService.uploadFile(originalFile);

      // 关闭对话框
      if (dialogOpened) {
        Navigator.of(Get.context!).pop();
        dialogOpened = false;
      }

      // 等待对话框完全关闭
      await Future.delayed(const Duration(milliseconds: 300));

      if (result['success'] == true) {
        // 标记为已上传
        originalFile.uploaded = true;
        await fileStorageService.saveEnforcementFile(originalFile);

        // 刷新列表
        loadFiles();

        ToastUtil.success('上传成功');
      } else {
        ToastUtil.error('上传失败: ${result['error']}');
      }
    } catch (e, stackTrace) {
      // 关闭对话框
      if (dialogOpened) {
        try {
          Navigator.of(Get.context!).pop();
        } catch (e, stackTrace) {
          // 忽略
        }
      }

      // 等待对话框完全关闭
      await Future.delayed(const Duration(milliseconds: 300));

      ToastUtil.error('上传失败: $e');
    } finally {
      _isUploading = false;
    }
  }

  /// 批量上传
  Future<void> batchUploadSelected() async {
    if (selectedFiles.isEmpty) {
      ToastUtil.warning('请选择要上传的文件');
      return;
    }

    final filesToUpload = filteredFiles
        .where((f) => selectedFiles.contains(f.id) && !f.uploaded)
        .toList();

    if (filesToUpload.isEmpty) {
      ToastUtil.warning('选中的文件都已上传');
      return;
    }

    // 防止重复上传
    if (_isUploading) {
      ToastUtil.warning('请等待当前上传完成');
      return;
    }

    _isUploading = true;
    bool dialogOpened = false;

    try {
      // 显示加载对话框 - 使用 showDialog 而不是 Get.dialog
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
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text(
                    '批量上传中...',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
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

      // 获取原始文件对象列表
      final allFiles = fileStorageService.getAllFiles();
      final originalFilesToUpload = <EnforcementFile>[];

      for (var file in filesToUpload) {
        final originalFile = allFiles.firstWhere((f) => f.id == file.id);
        originalFilesToUpload.add(originalFile);
      }

      // 调用批量上传服务
      final result = await fileUploadService.batchUploadFiles(
        originalFilesToUpload,
      );

      // 更新上传状态 - 只标记成功上传的文件
      int successCount = result['success'] ?? 0;
      final failedFiles = result['failedFiles'] as List<String>? ?? [];

      for (var file in originalFilesToUpload) {
        // 只有不在失败列表中的文件才标记为已上传
        if (!failedFiles.contains(file.fileName)) {
          file.uploaded = true;
          await fileStorageService.saveEnforcementFile(file);
        }
      }

      // 刷新列表
      loadFiles();
      exitBatchMode();

      // 关闭对话框
      if (dialogOpened) {
        Navigator.of(Get.context!).pop();
        dialogOpened = false;
      }

      // 等待对话框完全关闭
      await Future.delayed(const Duration(milliseconds: 300));

      if (failedFiles.isEmpty) {
        ToastUtil.success('成功上传 $successCount 个文件');
      } else {
        ToastUtil.warning('成功: $successCount 个，失败: ${failedFiles.length} 个');
      }
    } catch (e, stackTrace) {
      // 关闭对话框
      if (dialogOpened) {
        try {
          Navigator.of(Get.context!).pop();
        } catch (e, stackTrace) {
          // 忽略
        }
      }

      // 等待对话框完全关闭
      await Future.delayed(const Duration(milliseconds: 300));

      ToastUtil.error('批量上传失败: $e');
    } finally {
      _isUploading = false;
    }
  }

  /// 预览图片
  void previewImage(EnforcementFileDisplay file) {
    if (file.type != FileType.photo) {
      ToastUtil.warning('只支持预览图片');
      return;
    }

    // 从存储中获取原始文件记录
    final allFiles = fileStorageService.getAllFiles();
    final originalFile = allFiles.firstWhere((f) => f.id == file.id);

    // 使用统一的图片预览组件，本地文件使用 file:// 协议
    Get.to(() => ImagePreview(imageUrl: 'file://${originalFile.filePath}'));
  }

  /// 删除文件
  Future<void> deleteFile(EnforcementFileDisplay file) async {
    BrnDialogManager.showConfirmDialog(
      Get.context!,
      title: '确认删除',
      message: '确定要删除这个${_getFileTypeLabel(file.type)}吗？',
      cancel: '取消',
      confirm: '删除',
      onConfirm: () async {
        Get.back();
        try {
          // 从存储中删除
          await fileStorageService.deleteEnforcementFile(file.id);

          // 刷新列表
          loadFiles();

          Get.snackbar('成功', '删除成功');
        } catch (e, stackTrace) {
          Get.snackbar('错误', '删除失败: $e');
        }
      },
      onCancel: () {
        Get.back();
      },
    );
  }

  /// 批量删除
  Future<void> batchDelete() async {
    if (selectedFiles.isEmpty) {
      Get.snackbar('提示', '请选择要删除的文件');
      return;
    }

    BrnDialogManager.showConfirmDialog(
      Get.context!,
      title: '确认删除',
      message: '确定要删除选中的 ${selectedFiles.length} 个文件吗？',
      cancel: '取消',
      confirm: '删除',
      onConfirm: () async {
        Get.back();
        try {
          // 收集要删除的文件ID（转换为列表，避免在迭代时修改集合）
          final fileIdsToDelete = selectedFiles.toList();

          // 逐个删除文件
          for (final fileId in fileIdsToDelete) {
            try {
              await fileStorageService.deleteEnforcementFile(fileId);
            } catch (e, stackTrace) {
              AppLogger.e('删除文件失败: $fileId, 错误: $e', error: e, stackTrace: stackTrace);
              // 继续删除其他文件
            }
          }

          // 刷新列表
          loadFiles();
          exitBatchMode();

          Get.snackbar('成功', '批量删除成功');
        } catch (e, stackTrace) {
          AppLogger.e('批量删除失败: $e', error: e, stackTrace: stackTrace);
          Get.snackbar('错误', '批量删除失败: $e');
        }
      },
      onCancel: () {
        Get.back();
      },
    );
  }

  /// 清空所有记录
  Future<void> clearAll() async {
    BrnDialogManager.showConfirmDialog(
      Get.context!,
      title: '确认清空',
      message: '确定要清空所有执法记录吗？此操作不可恢复！',
      cancel: '取消',
      confirm: '清空',
      onConfirm: () {
        Get.back(); // 先关闭对话框
        _performClearAll(); // 然后执行清空操作
      },
      onCancel: () {
        Get.back();
      },
    );
  }

  /// 执行清空操作
  Future<void> _performClearAll() async {
    bool dialogOpened = false;

    try {
      // 显示加载对话框 - 使用 showDialog 而不是 Get.dialog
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
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text(
                    '清空中...',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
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

      // 获取所有文件ID（先收集，再删除，避免迭代时修改列表）
      final allFiles = fileStorageService.getAllFiles();
      final fileIds = allFiles.map((f) => f.id).toList();

      // 逐个删除文件
      for (final fileId in fileIds) {
        try {
          await fileStorageService.deleteEnforcementFile(fileId);
        } catch (e, stackTrace) {
          AppLogger.e('删除文件失败: $fileId, 错误: $e', error: e, stackTrace: stackTrace);
          // 继续删除其他文件
        }
      }

      // 刷新列表
      loadFiles();

      // 关闭对话框
      if (dialogOpened) {
        Navigator.of(Get.context!).pop();
        dialogOpened = false;
      }

      // 等待对话框完全关闭
      await Future.delayed(const Duration(milliseconds: 300));

      ToastUtil.success('已清空');
    } catch (e, stackTrace) {
      AppLogger.e('清空失败: $e', error: e, stackTrace: stackTrace);

      // 关闭对话框
      if (dialogOpened) {
        try {
          Navigator.of(Get.context!).pop();
        } catch (e, stackTrace) {
          // 忽略
        }
      }

      // 等待对话框完全关闭
      await Future.delayed(const Duration(milliseconds: 300));

      loading.value = false; // 确保重置 loading 状态
      ToastUtil.error('清空失败: $e');
    }
  }

  /// 格式化文件大小
  String formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }

  /// 格式化时长
  String formatDuration(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  FileType _getFileType(String filter) {
    switch (filter) {
      case 'photo':
        return FileType.photo;
      case 'video':
        return FileType.video;
      case 'audio':
        return FileType.audio;
      default:
        return FileType.photo;
    }
  }

  String _getFileTypeLabel(FileType type) {
    switch (type) {
      case FileType.photo:
        return '照片';
      case FileType.video:
        return '视频';
      case FileType.audio:
        return '录音';
    }
  }
}
