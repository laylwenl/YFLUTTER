import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/realtime_enforcement_controller.dart';

/// 水印信息组件
class WatermarkWidget extends StatelessWidget {
  final RealtimeEnforcementController controller;

  const WatermarkWidget({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    // 水印不受关怀模式影响，固定文本缩放为 1.0
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaler: const TextScaler.linear(1.0),
      ),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.only(
          top: MediaQuery.of(context).padding.top + 60,
          left: 20,
          right: 20,
          bottom: 20,
        ),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.black.withValues(alpha: 0.6),
              Colors.transparent,
            ],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 设备ID
            Obx(() => _buildInfoRow(
                  Icons.devices,
                  '设备ID',
                  controller.deviceId.value.isEmpty
                      ? '未连接'
                      : controller.deviceId.value,
                )),
            const SizedBox(height: 8),

            // 当前时间
            Obx(() => _buildInfoRow(
                  Icons.access_time,
                  '时间',
                  controller.currentTime.value,
                )),
            const SizedBox(height: 8),

            // GPS位置
            Obx(() {
              final location = controller.locationService.currentLocation.value;
              final locationText = location != null
                  ? controller.locationService.formatLocation(location)
                  : '获取中...';
              return _buildInfoRow(
                Icons.location_on,
                'GPS',
                locationText,
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: Colors.white, size: 16),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
