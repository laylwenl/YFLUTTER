import '../../core/network/api_response.dart';
import '../models/cylinder_model.dart';
import '../providers/cylinder_provider.dart';

class CylinderRepository {
  final CylinderProvider _cylinderProvider = CylinderProvider();

  /// 获取气瓶列表
  Future<PageData<CylinderModel>> getCylinderList({
    int page = 1,
    int pageSize = 20,
    Map<String, dynamic>? filters,
  }) async {
    try {
      return await _cylinderProvider.getCylinderList(
        page: page,
        pageSize: pageSize,
        filters: filters,
      );
    } catch (e) {
      rethrow;
    }
  }

  /// 获取气瓶详情
  Future<CylinderModel> getCylinderDetail(int id) async {
    try {
      return await _cylinderProvider.getCylinderDetail(id);
    } catch (e) {
      rethrow;
    }
  }

  /// 创建气瓶
  Future<CylinderModel> createCylinder(Map<String, dynamic> data) async {
    try {
      return await _cylinderProvider.createCylinder(data);
    } catch (e) {
      rethrow;
    }
  }

  /// 更新气瓶
  Future<CylinderModel> updateCylinder(int id, Map<String, dynamic> data) async {
    try {
      return await _cylinderProvider.updateCylinder(id, data);
    } catch (e) {
      rethrow;
    }
  }

  /// 删除气瓶
  Future<bool> deleteCylinder(int id) async {
    try {
      return await _cylinderProvider.deleteCylinder(id);
    } catch (e) {
      rethrow;
    }
  }
}
