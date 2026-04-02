import 'package:permission_handler/permission_handler.dart';

/// 权限管理服务
///
/// 封装 permission_handler，提供统一的权限检查、请求和状态查询接口。
///
/// 示例：
/// ```dart
/// final service = PermissionService();
///
/// // 请求相机权限
/// final granted = await service.request(Permission.camera);
///
/// // 检查权限状态
/// final status = await service.check(Permission.camera);
/// ```
class PermissionService {
  /// 检查权限状态
  Future<PermissionStatus> check(Permission permission) {
    return permission.status;
  }

  /// 请求单个权限，返回是否已授权
  Future<bool> request(Permission permission) async {
    final status = await permission.request();
    return status.isGranted;
  }

  /// 批量请求权限，返回每个权限的状态
  Future<Map<Permission, PermissionStatus>> requestMultiple(List<Permission> permissions) {
    return permissions.request();
  }

  /// 是否已授权
  Future<bool> isGranted(Permission permission) async {
    return (await permission.status).isGranted;
  }

  /// 是否被永久拒绝
  Future<bool> isPermanentlyDenied(Permission permission) async {
    return (await permission.status).isPermanentlyDenied;
  }

  /// 跳转到系统应用设置页（用于引导用户手动开启权限）
  Future<bool> openSettings() {
    return openAppSettings();
  }

  /// 请求权限，若被永久拒绝则跳转设置页
  ///
  /// 返回 true 表示权限已授权，false 表示未授权
  Future<bool> requestOrOpenSettings(Permission permission) async {
    final status = await permission.request();
    if (status.isGranted) return true;
    if (status.isPermanentlyDenied) {
      await openAppSettings();
    }
    return false;
  }
}
