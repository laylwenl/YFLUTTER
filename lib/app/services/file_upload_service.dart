import 'dart:io';
import 'package:get/get.dart';
import 'package:dio/dio.dart' as dio;
import 'package:http_parser/http_parser.dart';
import '../data/models/enforcement_file.dart';
import '../core/network/dio_client.dart';
import '../core/utils/app_logger.dart';

/// 文件上传服务
class FileUploadService extends GetxService {
  final DioClient _dioClient = DioClient.instance;

  // 上传进度
  final uploadProgress = <String, double>{}.obs;
  final isUploading = <String, bool>{}.obs;

  /// 上传单个文件
  Future<Map<String, dynamic>> uploadFile(EnforcementFile file) async {
    
    
    
    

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

      // 构建 URL，deviceId 作为查询参数
      final deviceId = file.deviceId ?? '';
      final url = '/file/law-record/upload?deviceId=$deviceId';

      

      // 使用 DioClient 的 dio 实例上传文件
      final response = await _dioClient.dio.post(
        url,
        data: formData,
        onSendProgress: (sent, total) {
          final progress = sent / total;
          uploadProgress[file.id] = progress;
          
        },
      );

      isUploading[file.id] = false;
      uploadProgress[file.id] = 1.0;

      
      

      // 检查响应状态 - 只要 code 为 200 就是成功
      final responseData = response.data as Map<String, dynamic>;
      final code = responseData['code'];

      if (code == 200 || code == 0) {
        
        return {'success': true, 'url': '', 'id': ''};
      }

      // 服务器返回错误
      final message = responseData['message'];
      AppLogger.e('服务器错误 (code: $code): $message');
      return {'success': false, 'error': message ?? '上传失败'};
    } catch (e, stackTrace) {
      isUploading[file.id] = false;
      uploadProgress[file.id] = 0.0;

      AppLogger.e('文件上传失败', error: e, stackTrace: stackTrace);

      return {'success': false, 'error': e.toString()};
    }
  }

  /// 批量上传文件
  Future<Map<String, dynamic>> batchUploadFiles(
    List<EnforcementFile> files,
  ) async {
    
    

    int successCount = 0;
    int failedCount = 0;
    final List<String> failedFiles = [];

    for (final file in files) {
      if (file.uploaded) {
        
        successCount++;
        continue;
      }

      try {
        final result = await uploadFile(file);
        if (result['success'] == true) {
          successCount++;
        } else {
          failedCount++;
          failedFiles.add(file.fileName);
        }
      } catch (e, stackTrace) {
        failedCount++;
        failedFiles.add(file.fileName);
        AppLogger.e('上传失败: ${file.fileName}, 错误: $e', error: e, stackTrace: stackTrace);
      }

      // 避免请求过快
      await Future.delayed(const Duration(milliseconds: 500));
    }

    
    

    return {
      'success': successCount,
      'failed': failedCount,
      'failedFiles': failedFiles,
    };
  }

  /// 取消上传
  void cancelUpload(String fileId) {
    isUploading[fileId] = false;
    uploadProgress[fileId] = 0.0;
    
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

  /// 上传会话所有文件
  Future<Map<String, dynamic>> uploadSessionFiles(
    List<EnforcementFile> files,
  ) async {
    

    // 过滤未上传的文件
    final unuploadedFiles = files.where((f) => !f.uploaded).toList();

    if (unuploadedFiles.isEmpty) {
      
      return {'success': files.length, 'failed': 0, 'failedFiles': []};
    }

    return await batchUploadFiles(unuploadedFiles);
  }

  /// 重试上传失败的文件
  Future<Map<String, dynamic>> retryFailedUploads(
    List<EnforcementFile> files,
  ) async {
    

    final failedFiles = files.where((f) => !f.uploaded).toList();

    if (failedFiles.isEmpty) {
      
      return {'success': 0, 'failed': 0, 'failedFiles': []};
    }

    return await batchUploadFiles(failedFiles);
  }

  /// 获取文件的 Content-Type
  MediaType? _getContentType(FileType type) {
    switch (type) {
      case FileType.photo:
        return MediaType('image', 'jpeg');
      case FileType.video:
        return MediaType('video', 'mp4');
      case FileType.audio:
        // 音频文件使用 audio/mpeg 而不是 audio/mp4
        return MediaType('audio', 'mpeg');
    }
  }
}
