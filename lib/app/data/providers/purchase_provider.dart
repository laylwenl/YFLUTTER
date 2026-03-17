import '../../core/network/api_response.dart';
import '../../core/network/dio_client.dart';
import '../models/purchase_model.dart';
import 'package:dio/dio.dart' as dio;
import 'package:image_picker/image_picker.dart';
import 'package:http_parser/http_parser.dart';

/// 进货台账相关 API
class PurchaseProvider {
  final DioClient _client = DioClient.instance;

  /// 获取进货台账列表
  Future<PageData<PurchaseModel>> getPurchaseList({
    required int pageNum,
    required int pageSize,
    String? supplierName,
  }) async {
    return await _client.get<PageData<PurchaseModel>>(
      '/trace/purchase/ledger/list',
      queryParameters: {
        'pageNum': pageNum,
        'pageSize': pageSize,
        if (supplierName != null) 'supplierName': supplierName,
      },
      parser: (data) => PageData.fromJsonSafe<PurchaseModel>(
        data,
        PurchaseModel.fromJson,
        pageNum: pageNum,
        pageSize: pageSize,
      ),
    );
  }

  /// 获取进货台账详情
  Future<PurchaseModel> getPurchaseDetail(int id) async {
    return await _client.get<PurchaseModel>(
      '/trace/purchase/ledger/$id',
      parser: (data) => PurchaseModel.fromJson(data as Map<String, dynamic>),
    );
  }

  /// 创建进货台账
  Future<PurchaseModel> createPurchase(Map<String, dynamic> data) async {
    return await _client.post<PurchaseModel>(
      '/trace/purchase/ledger',
      data: data,
      parser: (data) {
        // API 返回 data: null，创建一个空的 PurchaseModel
        if (data == null) {
          return PurchaseModel(
            foodId: null,
            foodCode: null,
            supplierId: null,
            purchaseDate: null,
            quantity: null,
            unit: null,
            voucherType: null,
            voucherNumber: null,
            inspector: null,
            inspectionReport: null,
            storageConditions: null,
          );
        }
        return PurchaseModel.fromJson(data as Map<String, dynamic>);
      },
    );
  }

  /// 更新进货台账
  Future<PurchaseModel> updatePurchase(Map<String, dynamic> data) async {
    return await _client.put<PurchaseModel>(
      '/trace/purchase/ledger',
      data: data,
      parser: (data) {
        // API 返回 data: null，创建一个空的 PurchaseModel
        if (data == null) {
          return PurchaseModel(
            foodId: null,
            foodCode: null,
            supplierId: null,
            purchaseDate: null,
            quantity: null,
            unit: null,
            voucherType: null,
            voucherNumber: null,
            inspector: null,
            inspectionReport: null,
            storageConditions: null,
          );
        }
        return PurchaseModel.fromJson(data as Map<String, dynamic>);
      },
    );
  }

  /// 删除进货台账
  Future<void> deletePurchase(int id) async {
    await _client.delete<void>('/trace/purchase/ledger/$id');
  }

  /// 根据食品ID获取供应商列表
  Future<List<Map<String, dynamic>>> getFoodSuppliers(int foodId) async {
    return await _client.get<List<Map<String, dynamic>>>(
      '/trace/food-supplier/suppliers',
      queryParameters: {'foodId': foodId},
      parser: (data) {
        // API 返回的是分页数据结构: { total, list, ... }
        if (data is Map<String, dynamic>) {
          final list = data['list'];
          if (list is List) {
            return list.map((item) => item as Map<String, dynamic>).toList();
          }
        }
        // 如果是直接的数组
        if (data is List) {
          return data.map((item) => item as Map<String, dynamic>).toList();
        }
        return [];
      },
    );
  }

  /// 批量上传图片
  Future<List<Map<String, dynamic>>> batchUploadImages(
    List<XFile> images,
  ) async {
    print('[PurchaseProvider] ========== 批量上传图片 ==========');
    print('[PurchaseProvider] 文件数量: ${images.length}');

    try {
      // 准备表单数据 - 多个文件使用相同的字段名 'files'
      final List<dio.MultipartFile> files = [];

      for (var image in images) {
        files.add(
          await dio.MultipartFile.fromFile(
            image.path,
            filename: image.name,
            contentType: MediaType('image', 'jpeg'),
          ),
        );
      }

      final formData = dio.FormData.fromMap({'files': files});

      // 使用 DioClient 的 dio 实例上传
      final response = await _client.dio.post(
        '/file/upload/batch',
        data: formData,
      );

      print('[PurchaseProvider] ✅ 批量上传成功');
      print('[PurchaseProvider] 响应: ${response.data}');

      // 检查响应状态
      final responseData = response.data as Map<String, dynamic>;
      final code = responseData['code'];
      final message = responseData['message'];

      if (code != 0 && code != 200) {
        print('[PurchaseProvider] ❌ 服务器错误: $message');
        throw Exception(message ?? '上传失败');
      }

      // 提取数据 - 兼容多种返回格式
      final data = responseData['data'];
      final List<Map<String, dynamic>> uploadedFiles = [];

      if (data is List) {
        // 直接返回数组
        for (var item in data) {
          if (item is Map) {
            uploadedFiles.add({
              'fileUrl': item['fileUrl'] ?? item['url'] ?? item['path'] ?? '',
              'fileId': item['fileId'] ?? item['id'],
            });
          }
        }
      } else if (data is Map) {
        // 返回对象，可能包含 urls 字段
        if (data['urls'] is List) {
          for (var url in data['urls']) {
            if (url is String) {
              uploadedFiles.add({'fileUrl': url});
            } else if (url is Map) {
              uploadedFiles.add({
                'fileUrl': url['fileUrl'] ?? url['url'] ?? url['path'] ?? '',
                'fileId': url['fileId'] ?? url['id'],
              });
            }
          }
        } else {
          // 单个文件对象
          uploadedFiles.add({
            'fileUrl': data['fileUrl'] ?? data['url'] ?? data['path'] ?? '',
            'fileId': data['fileId'] ?? data['id'],
          });
        }
      }

      return uploadedFiles;
    } catch (e) {
      print('[PurchaseProvider] ❌ 批量上传失败: $e');
      rethrow;
    }
  }
}
