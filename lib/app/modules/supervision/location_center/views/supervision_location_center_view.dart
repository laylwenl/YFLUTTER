import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:bruno/bruno.dart';
import '../../../../widgets/index.dart';
import '../controllers/supervision_location_center_controller.dart';
import '../widgets/flutter_map_widget.dart';

class SupervisionLocationCenterView
    extends GetView<SupervisionLocationCenterController> {
  const SupervisionLocationCenterView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: const CommonAppBar(title: '定位中心'),
      body: Column(
        children: [
          // 地图容器（占据大部分空间）
          Expanded(child: _buildMapContainer()),
          // 位置信息面板和操作按钮
          _buildBottomSection(),
        ],
      ),
    );
  }

  /// 地图容器
  Widget _buildMapContainer() {
    return Container(
      margin: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12.r),
        child: const FlutterMapWidget(),
      ),
    );
  }

  /// 底部区域（信息面板 + 操作按钮）
  Widget _buildBottomSection() {
    return Container(
      padding: EdgeInsets.all(12.w),
      child: Column(
        children: [
          _buildInfoPanel(),
          SizedBox(height: 12.h),
          _buildActionButtons(),
        ],
      ),
    );
  }

  /// 位置信息面板
  Widget _buildInfoPanel() {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Obx(
        () => Column(
          children: [
            _buildInfoRow('地址', controller.address.value),
            Divider(height: 20.h, color: const Color(0xFFF0F0F0)),
            _buildInfoRow('经度', controller.longitude.value.toStringAsFixed(6)),
            Divider(height: 20.h, color: const Color(0xFFF0F0F0)),
            _buildInfoRow('纬度', controller.latitude.value.toStringAsFixed(6)),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 60.w,
            child: Text(
              '$label：',
              style: TextStyle(fontSize: 14.sp, color: const Color(0xFF666666)),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 14.sp,
                color: const Color(0xFF333333),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 操作按钮
  Widget _buildActionButtons() {
    return BrnBigMainButton(title: '刷新定位', onTap: controller.refreshLocation);
  }
}
