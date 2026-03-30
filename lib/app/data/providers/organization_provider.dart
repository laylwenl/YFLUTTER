/*
 * @Author: 刘文龙
 * @Description: 注释
 * @Date: 2026-03-27 08:53:09
 * @LastEditors: 刘文龙
 * @LastEditTime: 2026-03-27 09:50:43
 * @FilePath: /food-app-flutter/lib/app/data/providers/organization_provider.dart
 */
import '../../core/network/dio_client.dart';
import '../../core/utils/app_logger.dart';
import '../models/organization_model.dart';

class OrganizationProvider {
  final DioClient _client = DioClient.instance;

  /// 获取组织机构树
  Future<List<OrganizationModel>> getOrganizationTree() async {
    try {
      final data = await _client.get<dynamic>('/system/organization/tree');

      if (data == null) {
        return [];
      }

      if (data is! List) {
        AppLogger.w('组织机构数据格式错误: data不是List类型');
        return [];
      }

      final result = <OrganizationModel>[];
      for (var i = 0; i < data.length; i++) {
        try {
          final item = data[i];
          if (item is Map<String, dynamic>) {
            result.add(OrganizationModel.fromJson(item));
          }
        } catch (e, stackTrace) {
          AppLogger.e('解析组织机构数据项[$i]失败', error: e, stackTrace: stackTrace);
        }
      }

      return result;
    } catch (e, stackTrace) {
      AppLogger.e('获取组织机构树失败', error: e, stackTrace: stackTrace);
      rethrow;
    }
  }
}
