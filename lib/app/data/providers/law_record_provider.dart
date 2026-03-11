import '../models/law_record_model.dart';
import '../../core/network/dio_client.dart';

/// 执法记录API提供者
class LawRecordProvider {
  final DioClient _dioClient = DioClient.instance;

  /// 获取执法记录列表
  Future<LawRecordPageResponse> getLawRecordPage({
    int pageNum = 1,
    int pageSize = 10,
    String? fileName,
    String? officerName,
    String? badgeNumber,
    String? deviceId,
    String? fileCategory,
  }) async {
    final params = {
      'pageNum': pageNum,
      'pageSize': pageSize,
      if (fileName != null && fileName.isNotEmpty) 'fileName': fileName,
      if (officerName != null && officerName.isNotEmpty)
        'officerName': officerName,
      if (badgeNumber != null && badgeNumber.isNotEmpty)
        'badgeNumber': badgeNumber,
      if (deviceId != null && deviceId.isNotEmpty) 'deviceId': deviceId,
      if (fileCategory != null && fileCategory.isNotEmpty)
        'fileCategory': fileCategory,
    };

    final response = await _dioClient.get(
      '/file/law-record/page',
      queryParameters: params,
      parser: (data) => data,
    );
    return LawRecordPageResponse.fromJson(response);
  }

  /// 删除单个执法记录
  Future<void> deleteLawRecord(dynamic id) async {
    await _dioClient.delete('/file/law-record/$id');
  }

  /// 批量删除执法记录
  Future<void> batchDeleteLawRecord(List<dynamic> ids) async {
    await _dioClient.delete('/file/law-record/batch', data: ids);
  }

  /// 获取文件预览和下载链接
  Future<LawRecordUrlsResponse> getLawRecordUrls(dynamic id) async {
    final response = await _dioClient.get(
      '/file/law-record/$id/urls',
      parser: (data) => data,
    );
    return LawRecordUrlsResponse.fromJson(response);
  }
}
