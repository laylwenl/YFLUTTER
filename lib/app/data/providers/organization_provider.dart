/*
 * @Author: 刘文龙
 * @Description: 注释
 * @Date: 2026-03-27 08:53:09
 * @LastEditors: 刘文龙
 * @LastEditTime: 2026-03-27 09:50:43
 * @FilePath: /food-app-flutter/lib/app/data/providers/organization_provider.dart
 */
import '../../core/network/dio_client.dart';
import '../models/organization_model.dart';

class OrganizationProvider {
  final DioClient _client = DioClient.instance;

  /// 获取组织机构树
  Future<List<OrganizationModel>> getOrganizationTree() async {
    try {
      // DioClient.get() 已经自动解析到 data 层级，直接返回的就是 data 的内容
      final data = await _client.get<dynamic>('/system/organization/tree');

      if (data == null) {
        print('组织机构数据为空');
        return [];
      }

      if (data is! List) {
        print('组织机构数据格式错误: data不是List类型，实际类型: ${data.runtimeType}');
        return [];
      }

      final result = <OrganizationModel>[];
      for (var i = 0; i < data.length; i++) {
        try {
          final item = data[i];
          if (item is Map<String, dynamic>) {
            result.add(OrganizationModel.fromJson(item));
          } else {
            print('组织机构数据项[$i]格式错误: 不是Map类型');
          }
        } catch (e) {
          print('解析组织机构数据项[$i]失败: $e');
        }
      }

      print('成功解析 ${result.length} 个组织机构');
      return result;
    } catch (e) {
      print('获取组织机构树失败: $e');
      rethrow;
    }
  }
}
