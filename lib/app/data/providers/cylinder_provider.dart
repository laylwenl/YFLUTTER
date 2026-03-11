import '../../core/network/dio_client.dart';
import '../../core/network/api_response.dart';
import '../models/cylinder_model.dart';

class CylinderProvider {
  final DioClient _dioClient = DioClient.instance;

  /// 获取气瓶列表（分页）
  /// 
  /// 示例：
  /// ```dart
  /// final pageData = await cylinderProvider.getCylinderList(page: 1, pageSize: 20);
  /// print('总数: ${pageData.total}');
  /// print('列表: ${pageData.list}');
  /// ```
  Future<PageData<CylinderModel>> getCylinderList({
    int page = 1,
    int pageSize = 20,
    Map<String, dynamic>? filters,
  }) async {
    return await _dioClient.get<PageData<CylinderModel>>(
      '/cylinder/list',
      queryParameters: {
        'page': page,
        'pageSize': pageSize,
        ...?filters,
      },
      parser: (data) => PageData.fromJson(
        data as Map<String, dynamic>,
        CylinderModel.fromJson,
      ),
    );
  }

  /// 获取气瓶详情
  Future<CylinderModel> getCylinderDetail(int id) async {
    return await _dioClient.get<CylinderModel>(
      '/cylinder/$id',
      parser: (data) => CylinderModel.fromJson(data as Map<String, dynamic>),
    );
  }

  /// 创建气瓶
  Future<CylinderModel> createCylinder(Map<String, dynamic> data) async {
    return await _dioClient.post<CylinderModel>(
      '/cylinder/create',
      data: data,
      parser: (data) => CylinderModel.fromJson(data as Map<String, dynamic>),
    );
  }

  /// 更新气瓶
  Future<CylinderModel> updateCylinder(int id, Map<String, dynamic> data) async {
    return await _dioClient.put<CylinderModel>(
      '/cylinder/$id',
      data: data,
      parser: (data) => CylinderModel.fromJson(data as Map<String, dynamic>),
    );
  }

  /// 删除气瓶
  Future<bool> deleteCylinder(int id) async {
    return await _dioClient.delete<bool>(
      '/cylinder/$id',
      parser: (data) => true,
    );
  }
}
