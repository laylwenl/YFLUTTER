import '../../core/network/api_response.dart';
import '../../core/network/dio_client.dart';
import '../models/supplier_model.dart';

/// 企业档案相关 API
class EnterpriseProvider {
  final DioClient _client = DioClient.instance;

  /// 获取企业列表
  Future<PageData<SupplierModel>> getEnterpriseList({
    required int pageNum,
    required int pageSize,
    String? name,
    String? enterpriseStatus,
    String? enterpriseType,
  }) async {
    return await _client.get<PageData<SupplierModel>>(
      '/trace/enterprise/list',
      queryParameters: {
        'pageNum': pageNum,
        'pageSize': pageSize,
        if (name != null) 'name': name,
        if (enterpriseStatus != null) 'enterpriseStatus': enterpriseStatus,
        if (enterpriseType != null) 'enterpriseType': enterpriseType,
      },
      parser: (data) => PageData.fromJsonSafe<SupplierModel>(
        data,
        SupplierModel.fromJson,
        pageNum: pageNum,
        pageSize: pageSize,
      ),
    );
  }

  /// 获取企业详情
  Future<SupplierModel> getEnterpriseDetail(int id) async {
    return await _client.get<SupplierModel>(
      '/trace/enterprise/$id',
      parser: (data) => SupplierModel.fromJson(data as Map<String, dynamic>),
    );
  }

  /// 创建企业
  Future<SupplierModel> createEnterprise(Map<String, dynamic> data) async {
    return await _client.post<SupplierModel>(
      '/trace/enterprise',
      data: data,
      parser: (data) {
        if (data == null) {
          return SupplierModel.fromJson({});
        }
        return SupplierModel.fromJson(data as Map<String, dynamic>);
      },
    );
  }

  /// 更新企业
  Future<SupplierModel> updateEnterprise(Map<String, dynamic> data) async {
    return await _client.put<SupplierModel>(
      '/trace/enterprise',
      data: data,
      parser: (data) {
        if (data == null) {
          return SupplierModel.fromJson({});
        }
        return SupplierModel.fromJson(data as Map<String, dynamic>);
      },
    );
  }

  /// 删除企业
  Future<void> deleteEnterprise(int id) async {
    await _client.delete<void>('/trace/enterprise/$id');
  }

  /// 获取企业的供应商列表
  Future<PageData<SupplierModel>> getEnterpriseSupplierList({
    required int enterpriseId,
    required int pageNum,
    required int pageSize,
  }) async {
    return await _client.get<PageData<SupplierModel>>(
      '/trace/enterprise-supplier/suppliers',
      queryParameters: {
        'enterpriseId': enterpriseId,
        'pageNum': pageNum,
        'pageSize': pageSize,
      },
      parser: (data) => PageData.fromJsonSafe<SupplierModel>(
        data,
        SupplierModel.fromJson,
        pageNum: pageNum,
        pageSize: pageSize,
      ),
    );
  }

  /// 检查重复企业数据
  Future<List<SupplierModel>> checkDuplicateEnterprise({
    required String creditCode,
    required String licenseNumber,
    required String name,
    required String enterpriseType,
  }) async {
    return await _client.get<List<SupplierModel>>(
      '/trace/enterprise',
      queryParameters: {
        'creditCode': creditCode,
        'licenseNumber': licenseNumber,
        'name': name,
        'enterpriseType': enterpriseType,
      },
      parser: (data) {
        if (data is List) {
          return data
              .map(
                (item) => SupplierModel.fromJson(item as Map<String, dynamic>),
              )
              .toList();
        }
        return [];
      },
    );
  }

  /// OCR识别营业执照/证书
  Future<Map<String, dynamic>> uploadBusinessLicenseOCR(
    String filePath,
    String ocrType,
  ) async {
    return await _client.uploadFile(
      '/file/upload/ocr',
      filePath: filePath,
      data: {'ocrType': ocrType},
      parser: (data) => data as Map<String, dynamic>,
    );
  }

  /// 获取组织机构下的企业列表
  Future<List<int>> getOrgEnterprises({required int orgId}) async {
    print('========== 调用 getOrgEnterprises API ==========');
    print('orgId: $orgId');

    try {
      final result = await _client.get<List<int>>(
        '/system/org-enterprise/enterprises',
        queryParameters: {'orgId': orgId, 'pageNum': 1, 'pageSize': 9999},
        parser: (data) {
          print('API 返回数据类型: ${data.runtimeType}');
          print('API 返回数据: $data');

          if (data is List) {
            // 提取企业ID列表
            final ids = data
                .map((item) {
                  if (item is Map<String, dynamic>) {
                    final enterpriseId =
                        item['enterpriseId'] as int? ?? item['id'] as int? ?? 0;
                    print('解析项: $item -> enterpriseId: $enterpriseId');
                    return enterpriseId;
                  }
                  return 0;
                })
                .where((id) => id != 0)
                .toList();

            print('最终提取的企业ID列表: $ids');
            return ids;
          }

          print('数据不是List类型，返回空列表');
          return [];
        },
      );

      print('getOrgEnterprises 返回结果: $result');
      return result;
    } catch (e) {
      print('getOrgEnterprises 异常: $e');
      rethrow;
    }
  }

  /// 获取组织机构下的企业详细列表
  Future<List<SupplierModel>> getOrgEnterpriseList({required int orgId}) async {
    print('========== 调用 getOrgEnterpriseList API ==========');
    print('orgId: $orgId');

    try {
      final result = await _client.get<List<SupplierModel>>(
        '/system/org-enterprise/enterprises',
        queryParameters: {'orgId': orgId, 'pageNum': 1, 'pageSize': 9999},
        parser: (data) {
          print('API 返回数据类型: ${data.runtimeType}');
          print('API 返回数据: $data');

          // 检查是否是分页数据结构
          if (data is Map<String, dynamic>) {
            final list = data['list'];
            print('从 data.list 中提取数据，类型: ${list.runtimeType}');

            if (list is List) {
              final enterprises = list
                  .map((item) {
                    if (item is Map<String, dynamic>) {
                      print('解析企业项: ${item['name']}');
                      return SupplierModel.fromJson(item);
                    }
                    return null;
                  })
                  .where((item) => item != null)
                  .cast<SupplierModel>()
                  .toList();

              print('解析的企业列表数量: ${enterprises.length}');
              return enterprises;
            }
          }

          // 如果直接是 List（兼容旧接口）
          if (data is List) {
            final enterprises = data
                .map((item) {
                  if (item is Map<String, dynamic>) {
                    return SupplierModel.fromJson(item);
                  }
                  return null;
                })
                .where((item) => item != null)
                .cast<SupplierModel>()
                .toList();

            print('解析的企业列表数量: ${enterprises.length}');
            return enterprises;
          }

          print('数据格式不正确，返回空列表');
          return [];
        },
      );

      print('getOrgEnterpriseList 返回结果数量: ${result.length}');
      return result;
    } catch (e) {
      print('getOrgEnterpriseList 异常: $e');
      rethrow;
    }
  }

  /// 检查企业是否被其他监管所认领
  Future<List<Map<String, dynamic>>> checkEnterpriseClaimedByOthers({
    required int enterpriseId,
  }) async {
    print('========== 调用 checkEnterpriseClaimedByOthers API ==========');
    print('enterpriseId: $enterpriseId');

    try {
      final data = await _client.get<dynamic>(
        '/system/org-enterprise/orgs',
        queryParameters: {'enterpriseId': enterpriseId},
      );

      print('API 返回数据类型: ${data.runtimeType}');
      print('API 返回数据: $data');

      if (data is List) {
        final orgs = data
            .map((item) {
              if (item is Map<String, dynamic>) {
                return {
                  'id': item['id'],
                  'name': item['name'] as String? ?? '',
                  'phone': item['phone'] as String? ?? '',
                };
              }
              return null;
            })
            .where((item) => item != null)
            .cast<Map<String, dynamic>>()
            .toList();

        print('解析的组织机构列表: $orgs');
        return orgs;
      }

      print('数据不是List类型，返回空列表');
      return [];
    } catch (e) {
      print('checkEnterpriseClaimedByOthers 异常: $e');
      rethrow;
    }
  }

  /// 批量认领企业
  Future<void> batchClaimEnterprises({
    required int orgId,
    required List<int> enterpriseIds,
  }) async {
    print('========== 调用 batchClaimEnterprises API ==========');
    print('orgId: $orgId');
    print('enterpriseIds: $enterpriseIds');

    await _client.post<void>(
      '/system/org-enterprise/batch',
      data: {'orgId': orgId, 'enterpriseIds': enterpriseIds},
    );

    print('批量认领企业成功');
  }
}
