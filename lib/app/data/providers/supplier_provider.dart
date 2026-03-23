import '../../core/network/api_response.dart';
import '../../core/network/dio_client.dart';
import '../models/supplier_model.dart';

/// 供应商相关 API
class SupplierProvider {
  final DioClient _client = DioClient.instance;

  /// 获取供应商列表
  Future<PageData<SupplierModel>> getSupplierList({
    required int pageNum,
    required int pageSize,
    String? supplierName,
  }) async {
    return await _client.get<PageData<SupplierModel>>(
      '/trace/supplier/list',
      queryParameters: {
        'pageNum': pageNum,
        'pageSize': pageSize,
        if (supplierName != null) 'name': supplierName, // 修改参数名为 name
      },
      parser: (data) => PageData.fromJsonSafe<SupplierModel>(
        data,
        SupplierModel.fromJson,
        pageNum: pageNum,
        pageSize: pageSize,
      ),
    );
  }

  /// 获取供应商详情
  Future<SupplierModel> getSupplierDetail(int id) async {
    return await _client.get<SupplierModel>(
      '/trace/supplier/$id',
      parser: (data) => SupplierModel.fromJson(data as Map<String, dynamic>),
    );
  }

  /// 创建供应商
  Future<SupplierModel> createSupplier(Map<String, dynamic> data) async {
    return await _client.post<SupplierModel>(
      '/trace/supplier',
      data: data,
      parser: (responseData) {
        // 如果服务器返回 null，使用请求数据构造返回对象
        if (responseData == null) {
          return SupplierModel.fromJson(data);
        }
        return SupplierModel.fromJson(responseData as Map<String, dynamic>);
      },
    );
  }

  /// 更新供应商
  Future<SupplierModel> updateSupplier(Map<String, dynamic> data) async {
    return await _client.put<SupplierModel>(
      '/trace/supplier',
      data: data,
      parser: (responseData) {
        // 如果服务器返回 null，使用请求数据构造返回对象
        if (responseData == null) {
          return SupplierModel.fromJson(data);
        }
        return SupplierModel.fromJson(responseData as Map<String, dynamic>);
      },
    );
  }

  /// 删除供应商
  Future<void> deleteSupplier(int id) async {
    await _client.delete<void>('/trace/supplier/$id');
  }

  /// OCR识别营业执照/证书
  /// [filePath] 文件路径
  /// [ocrType] 证书类型：business-license（营业执照）等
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
}
