import 'dart:async';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import '../data/models/enforcement_file.dart';

/// GPS定位服务
class LocationService extends GetxService {
  StreamSubscription<Position>? _positionStream;
  final currentLocation = Rx<LocationInfo?>(null);
  final lastError = ''.obs;

  /// 获取当前位置
  Future<LocationInfo> getCurrentLocation() async {
    try {
      // 检查定位服务是否启用
      final bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        lastError.value = '定位服务未启用';
        throw Exception('定位服务未启用');
      }

      // 检查权限
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          lastError.value = '定位权限被拒绝';
          throw Exception('定位权限被拒绝');
        }
      }

      if (permission == LocationPermission.deniedForever) {
        lastError.value = '定位权限被永久拒绝';
        throw Exception('定位权限被永久拒绝');
      }

      // 获取位置
      final Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      final location = LocationInfo(
        longitude: position.longitude,
        latitude: position.latitude,
        altitude: position.altitude,
        speed: position.speed,
        direction: position.heading,
      );

      currentLocation.value = location;
      lastError.value = '';
      return location;
    } catch (e) {
      lastError.value = e.toString();
      rethrow;
    }
  }

  /// 开始监听位置变化
  void startWatch(Function(LocationInfo) onLocationUpdate) {
    _positionStream = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10, // 10米更新一次
      ),
    ).listen((Position position) {
      final location = LocationInfo(
        longitude: position.longitude,
        latitude: position.latitude,
        altitude: position.altitude,
        speed: position.speed,
        direction: position.heading,
      );
      currentLocation.value = location;
      onLocationUpdate(location);
    });
  }

  /// 停止监听位置变化
  void stopWatch() {
    _positionStream?.cancel();
    _positionStream = null;
  }

  /// 格式化位置信息
  String formatLocation([LocationInfo? location]) {
    final loc = location ?? currentLocation.value;
    if (loc == null) return '未获取位置';
    return '${loc.latitude.toStringAsFixed(6)}, ${loc.longitude.toStringAsFixed(6)}';
  }

  @override
  void onClose() {
    stopWatch();
    super.onClose();
  }
}
