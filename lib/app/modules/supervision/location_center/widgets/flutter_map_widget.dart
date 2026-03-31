import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../../../widgets/common_loading/common_loading.dart';
import '../controllers/supervision_location_center_controller.dart';

/// WebView + MineData 地图 Widget
class FlutterMapWidget extends GetView<SupervisionLocationCenterController> {
  const FlutterMapWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      // 如果还在加载位置，显示加载指示器
      if (controller.loading.value) {
        return const CommonLoading(message: '加载中...');
      }

      final lat = controller.latitude.value;
      final lon = controller.longitude.value;

      // 构建 HTML 地图
      final htmlContent = _buildMapHtml(lat, lon);

      // 只创建一次 WebViewController，存储在 controller 中
      if (controller.webViewController == null) {
        final webViewController = WebViewController();

        webViewController
          ..setJavaScriptMode(JavaScriptMode.unrestricted)
          ..setNavigationDelegate(
            NavigationDelegate(
              onPageFinished: (String url) {
                controller.onMapReady();
              },
            ),
          )
          ..loadHtmlString(htmlContent);

        controller.setWebViewController(webViewController);
      }

      return WebViewWidget(controller: controller.webViewController!);
    });
  }

  /// 构建地图 HTML - 使用 MineData 官方 API
  String _buildMapHtml(double lat, double lon) {
    final latStr = lat.toString();
    final lonStr = lon.toString();

    return '''
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="initial-scale=1,maximum-scale=1,user-scalable=no"/>
    <title>定位中心</title>
    <!-- 引入MineMap API插件 -->
    <link rel="stylesheet" href="https://minedata.cn/minemapapi/v2/latest/minemap.css" />
    <script src="https://minedata.cn/minemapapi/v2/latest/minemap.js"></script>
    <style>
        * { margin: 0; padding: 0; }
        html, body { width: 100%; height: 100%; }
        #map { width: 100%; height: 100%; }
    </style>
</head>
<body>
    <div id="map"></div>
    <script>
        // 全局参数设置
        minemap.domainUrl = 'https://minedata.cn';
        minemap.serverDomainUrl = 'https://ol-data.minedata.cn';
        minemap.spriteUrl = 'https://minedata.cn/minemapapi/sprite/latest/sprite';
        minemap.key = '229338230b8e4a3eb4d6125404474c81';
        
        // 初始化地图实例
        const map = new minemap.Map({
            container: 'map',
            style: 'https://minedata.cn/mine-support/assets/web/support-data/style/11001.json',
            center: [$lonStr, $latStr],
            zoom: 15,
            pitch: 0,
            maxZoom: 17,
            minZoom: 1,
            projection: 'MERCATOR',
            transformRequest: function (url, resourceType) {
                // 处理 URL 请求，确保所有资源正确加载
                if (resourceType === 'Glyphs' && url.indexOf('minedata.cn') === -1) {
                    url = url.replace(/^.*?\\//, 'https://minedata.cn/minemapapi/');
                    return { url: url };
                }
                if (resourceType === 'Image' && url.indexOf('minedata.cn') === -1) {
                    url = url.replace(/^.*?\\//, 'https://minedata.cn/minemapapi/');
                    return { url: url };
                }
                if (resourceType.indexOf('Sprite') !== -1 && url.indexOf('minedata.cn') === -1) {
                    url = 'https://minedata.cn/minemapapi/sprite/latest/sprite.json';
                    return { url: url };
                }
                return { url: url };
            }
        });
        
        let currentMarker = null;
        
        map.on('load', function () {
            console.log('地图资源加载完成！');
            addMarker($lonStr, $latStr);
        });
        
        function addMarker(lng, lat) {
            // 删除旧标记
            if (currentMarker) {
                currentMarker.remove();
            }
            
            // 添加新标记
            currentMarker = new minemap.Marker({
                draggable: false,
                anchor: 'center',
                color: '#FF0000',
                rotation: 0,
                pitchAlignment: 'map',
                rotationAlignment: 'map',
                scale: 1.2
            })
            .setLngLat([lng, lat])
            .setPopup(new minemap.Popup().setText('当前位置'))
            .addTo(map);
        }
        
        // 暴露给 Flutter 调用的方法
        window.updateMarkerLocation = function(lng, lat) {
            addMarker(lng, lat);
            map.flyTo({
                center: [lng, lat],
                zoom: 15,
                duration: 1000
            });
        };
        
        map.on('error', function(e) {
            console.error('地图加载错误:', e);
        });
    </script>
</body>
</html>
    ''';
  }
}
