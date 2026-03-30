import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../../../core/utils/toast_util.dart';

class SupervisionLocationCenterController extends GetxController {
  // 位置信息
  final longitude = 0.0.obs;
  final latitude = 0.0.obs;
  final address = '获取地址中...'.obs;
  final loading = true.obs;

  // 地图相关
  final mapStyle = Rxn<Map<String, dynamic>>();
  final mapLoading = false.obs;
  final mapLoaded = false.obs;
  final searchResults = <Map<String, dynamic>>[].obs;
  final searchKeyword = ''.obs;

  // WebView 控制器
  WebViewController? webViewController;

  @override
  void onInit() {
    super.onInit();
    getCurrentLocation();
  }

  /// 设置 WebView 控制器
  void setWebViewController(WebViewController controller) {
    webViewController = controller;
  }

  /// 获取当前位置
  Future<void> getCurrentLocation() async {
    loading.value = true;
    try {
      // 检查定位权限
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          ToastUtil.error('定位权限被拒绝');
          loading.value = false;
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        ToastUtil.error('定位权限被永久拒绝，请在设置中开启');
        loading.value = false;
        return;
      }

      // 获取当前位置
      final position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);

      longitude.value = position.longitude;
      latitude.value = position.latitude;

      // 获取地址
      await getAddressFromCoordinates(position.latitude, position.longitude);

      // 更新地图标记
      _updateMapMarker();

      ToastUtil.success('定位成功');
    } catch (e) {
      ToastUtil.error('定位失败: $e');
      // 使用默认位置
      longitude.value = 106.166084;
      latitude.value = 38.502054;
      address.value = '银川市';
      // 更新地图标记
      _updateMapMarker();
    } finally {
      loading.value = false;
    }
  }

  /// 根据坐标获取地址
  Future<void> getAddressFromCoordinates(double lat, double lon) async {
    try {
      final List<Placemark> placemarks = await placemarkFromCoordinates(lat, lon);
      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        address.value =
            '${place.administrativeArea ?? ''}${place.locality ?? ''}${place.subLocality ?? ''}${place.street ?? ''}';
      }
    } catch (e) {
      address.value = '地址解析失败';
    }
  }

  /// 刷新定位
  void refreshLocation() {
    getCurrentLocation();
  }

  /// 更新地图标记位置
  void _updateMapMarker() {
    if (webViewController == null) {
      return;
    }

    final lonStr = longitude.value.toString();
    final latStr = latitude.value.toString();
    final jsCode = 'window.updateMarkerLocation($lonStr, $latStr);';

    webViewController?.runJavaScript(jsCode).catchError((e) {
      // 忽略错误
    });
  }

  /// 地图加载完成回调
  void onMapReady() {
    mapLoaded.value = true;
  }
}
