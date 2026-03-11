import 'dart:io';
import 'package:get/get.dart';
import 'package:dio/dio.dart' as dio;
import '../data/models/enforcement_file.dart';
import '../core/network/dio_client.dart';

/// 文件上传服务
class FileUploadService extends GetxService {
  final dio.Dio _dio = DioClient.instance.dio;
  
  // 上传进度
  final uploadProgress = <String, double>{}.obs;
  final isUploading = <String, bool>{}.obs;

  /// 上传单个文件
  Future<Map<String, dynamic>> uploadFile(EnforcementFile file) async {
    print('[FileUpload] ========== 开始上传文件 ==========');
    print('[FileUpload] 文件ID: ${file.id}');
    print('[FileUpload] 文件类型: ${file.type.name}');
    print('[FileUpload] 文件路径: ${file.filePath}');
    
    try {
      isUploading[file.id] = true;
      uploadProgress[file.id] = 0.0;
      
      // 准备文件
      final fileToUpload = File(file.filePath);
      if (!await fileToUpload.exists()) {
        throw Exception('文件不存在: ${file.filePath}');
      }
      
      // 准备表单数据
      final formData = dio.FormData.fromMap({
        'file': await dio.MultipartFile.fromFile(
          file.filePath,
          filename: file.fileName,
        ),
        'type': file.type.name,
        'deviceId': file.deviceId ?? '',
        'createTime': file.createTime.toIso8601String(),
        'fileSize': file.fileSize,
        'duration': file.duration ?? 0,
        'longitude': file.location?.longitude ?? 0,
        'latitude': file.location?.latitude ?? 0,
        'address': file.location?.address ?? '',
      });
      
      // 上传文件
      final response = await _dio.post(
        '/api/enforcement/upload',
        data: formData,
        onSendProgress: (sent, total) {
          final progress = sent / total;
          uploadProgress[file.id] = progress;
          print('[FileUpload] 上传进度: ${(progress * 100).toStringAsFixed(1)}%');
        },
      );
      
      isUploading[file.id] = false;
      uploadProgress[file.id] = 1.0;
      
      print('[FileUpload] ✅ 文件上传成功');
      print('[FileUpload] 响应: ${response.data}');
      
      return {
        'success': true,
        'url': response.data['data']['url'] ?? '',
        'id': response.data['data']['id'] ?? '',
      };
    } catch (e) {
      isUploading[file.id] = false;
      uploadProgress[file.id] = 0.0;
      
      print('[FileUpload] ❌ 文件上传失败: $e');
      
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }

  /// 批量上传文件
  Future<Map<String, dynamic>> batchUploadFiles(List<EnforcementFile> files) async {
    print('[FileUpload] ========== 批量上传文件 ==========');
    print('[FileUpload] 文件数量: ${files.length}');
    
    int successCount = 0;
    int failedCount = 0;
    final List<String> failedFiles = [];
    
    for (final file in files) {
      if (file.uploaded) {
        print('[FileUpload] 文件已上传，跳过: ${file.fileName}');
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
      } catch (e) {
        failedCount++;
        failedFiles.add(file.fileName);
        print('[FileUpload] 上传失败: ${file.fileName}, 错误: $e');
      }
      
      // 避免请求过快
      await Future.delayed(const Duration(milliseconds: 500));
    }
    
    print('[FileUpload] ✅ 批量上传完成');
    print('[FileUpload] 成功: $successCount, 失败: $failedCount');
    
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
    print('[FileUpload] 取消上传: $fileId');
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
  Future<Map<String, dynamic>> uploadSessionFiles(List<EnforcementFile> files) async {
    print('[FileUpload] ========== 上传会话文件 ==========');
    
    // 过滤未上传的文件
    final unuploadedFiles = files.where((f) => !f.uploaded).toList();
    
    if (unuploadedFiles.isEmpty) {
      print('[FileUpload] 所有文件已上传');
      return {
        'success': files.length,
        'failed': 0,
        'failedFiles': [],
      };
    }
    
    return await batchUploadFiles(unuploadedFiles);
  }

  /// 重试上传失败的文件
  Future<Map<String, dynamic>> retryFailedUploads(List<EnforcementFile> files) async {
    print('[FileUpload] ========== 重试上传失败的文件 ==========');
    
    final failedFiles = files.where((f) => !f.uploaded).toList();
    
    if (failedFiles.isEmpty) {
      print('[FileUpload] 没有失败的文件');
      return {
        'success': 0,
        'failed': 0,
        'failedFiles': [],
      };
    }
    
    return await batchUploadFiles(failedFiles);
  }
}
