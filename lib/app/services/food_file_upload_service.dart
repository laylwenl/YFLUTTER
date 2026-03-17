import 'dart:io';
import 'package:get/get.dart';
import 'package:dio/dio.dart' as dio;
import 'package:http_parser/http_parser.dart';
import '../data/models/enforcement_file.dart';
import '../core/network/dio_client.dart';

/// 食品文件上传服务
class FoodFileUploadService extends GetxService {
  final DioClient _dioClient = DioClient.instance;

  // 上传进度
  final uploadProgress = <String, double>{}.obs;
  final isUploading = <String, bool>{}.obs;

  /// 上传单个文件
  Future<Map<String, dynamic>> uploadFile(EnforcementFile file) async {
    print('[FoodFileUpload] ========== 开始上传文件 ==========');
    print('[FoodFileUpload] 文件ID: ${file.id}');
    print('[FoodFileUpload] 文件类型: ${file.type.name}');
    print('[FoodFileUpload] 文件路径: ${file.filePath}');

    try {
      isUploading[file.id] = true;
      uploadProgress[file.id] = 0.0;

      // 准备文件
      final fileToUpload = File(file.filePath);
      if (!await fileToUpload.exists()) {
        throw Exception('文件不存在: ${file.filePath}');
      }

      // 准备表单数据 - 只发送 file 字段
      final formData = dio.FormData.fromMap({
        'file': await dio.MultipartFile.fromFile(
          file.filePath,
          filename: file.fileName,
          contentType: _getContentType(file.type),
        ),
      });

      // 构建 URL
      const url = '/file/upload';

      print('[FoodFileUpload] 上传URL: $url');

      // 使用 DioClient 的 dio 实例上传文件
      final response = await _dioClient.dio.post(
        url,
        data: formData,
        onSendProgress: (sent, total) {
          final progress = sent / total;
          uploadProgress[file.id] = progress;
          print(
            '[FoodFileUpload] 上传进度: ${(progress * 100).toStringAsFixed(1)}%',
          );
        },
      );

      isUploading[file.id] = false;
      uploadProgress[file.id] = 1.0;

      print('[FoodFileUpload] ✅ 文件上传成功');
      print('[FoodFileUpload] 响应: ${response.data}');

      // 检查响应状态
      final responseData = response.data as Map<String, dynamic>;
      final code = responseData['code'];
      final message = responseData['message'];

      if (code != 0 && code != 200) {
        // 服务器返回错误
        print('[FoodFileUpload] ❌ 服务器错误: $message');
        return {'success': false, 'error': message ?? '上传失败'};
      }

      // 提取数据
      final data = responseData['data'] as Map<String, dynamic>?;

      if (data == null) {
        print('[FoodFileUpload] ⚠️ 响应数据为空');
        return {'success': false, 'error': '上传失败：服务器未返回文件信息'};
      }

      return {
        'success': true,
        'url': data['url'] ?? data['fileUrl'] ?? data['path'] ?? '',
        'id': data['id'] ?? data['fileId'] ?? '',
      };
    } catch (e) {
      isUploading[file.id] = false;
      uploadProgress[file.id] = 0.0;

      print('[FoodFileUpload] ❌ 文件上传失败: $e');

      return {'success': false, 'error': e.toString()};
    }
  }

  /// 批量上传文件
  Future<Map<String, dynamic>> batchUploadFiles(
    List<EnforcementFile> files,
  ) async {
    print('[FoodFileUpload] ========== 批量上传文件 ==========');
    print('[FoodFileUpload] 文件数量: ${files.length}');

    int successCount = 0;
    int failedCount = 0;
    final List<String> failedFiles = [];
    final List<Map<String, dynamic>> uploadedFiles = [];

    for (final file in files) {
      if (file.uploaded) {
        print('[FoodFileUpload] 文件已上传，跳过: ${file.fileName}');
        successCount++;
        continue;
      }

      try {
        final result = await uploadFile(file);
        if (result['success'] == true) {
          successCount++;
          uploadedFiles.add({
            'fileUrl': result['url'] ?? '',
            'fileId': result['id'],
          });
        } else {
          failedCount++;
          failedFiles.add(file.fileName);
        }
      } catch (e) {
        failedCount++;
        failedFiles.add(file.fileName);
        print('[FoodFileUpload] 上传失败: ${file.fileName}, 错误: $e');
      }

      // 避免请求过快
      await Future.delayed(const Duration(milliseconds: 500));
    }

    print('[FoodFileUpload] ✅ 批量上传完成');
    print('[FoodFileUpload] 成功: $successCount, 失败: $failedCount');

    return {
      'success': successCount,
      'failed': failedCount,
      'failedFiles': failedFiles,
      'uploadedFiles': uploadedFiles,
    };
  }

  /// 取消上传
  void cancelUpload(String fileId) {
    isUploading[fileId] = false;
    uploadProgress[fileId] = 0.0;
    print('[FoodFileUpload] 取消上传: $fileId');
  }

  /// 获取上传进度
  double getProgress(String fileId) {
    return uploadProgress[fileId] ?? 0.0;
  }

  /// 检查是否正在上传
  bool isFileUploading(String fileId) {
    return isUploading[fileId] ?? false;
  }

  /// 清理上传状态
  void clearUploadStatus(String fileId) {
    uploadProgress.remove(fileId);
    isUploading.remove(fileId);
  }

  /// 获取文件的 Content-Type
  MediaType? _getContentType(FileType type) {
    switch (type) {
      case FileType.photo:
        return MediaType('image', 'jpeg');
      case FileType.video:
        return MediaType('video', 'mp4');
      case FileType.audio:
        return MediaType('audio', 'mpeg');
    }
  }
}
