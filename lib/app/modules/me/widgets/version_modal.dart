import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// 软件版本弹窗
class VersionModal extends StatelessWidget {
  final Map<String, dynamic> versionInfo;
  final VoidCallback onClose;

  const VersionModal({
    Key? key,
    required this.versionInfo,
    required this.onClose,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onClose,
      child: Container(
        color: Colors.black.withValues(alpha: 0.5),
        child: Center(
          child: GestureDetector(
            onTap: () {}, // 阻止点击穿透
            child: Container(
              width: 300.w,
              margin: EdgeInsets.symmetric(horizontal: 20.w),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // 标题
                  Container(
                    padding: EdgeInsets.all(16.w),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: const Color(0xFFE5E7EB),
                          width: 1.w,
                        ),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '软件版本',
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        GestureDetector(
                          onTap: onClose,
                          child: Icon(
                            Icons.close,
                            size: 20.sp,
                            color: const Color(0xFF999999),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // 内容
                  Padding(
                    padding: EdgeInsets.all(16.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildInfoRow('应用名称', versionInfo['appName'] ?? '-'),
                        SizedBox(height: 12.h),
                        _buildInfoRow('版本号', versionInfo['versionName'] ?? '-'),
                        SizedBox(height: 12.h),
                        _buildInfoRow(
                          '版本代码',
                          versionInfo['versionCode']?.toString() ?? '-',
                        ),
                        SizedBox(height: 12.h),
                        _buildInfoRow(
                          '平台',
                          _getPlatformText(versionInfo['platform']),
                        ),
                        SizedBox(height: 12.h),
                        _buildInfoRow(
                          '发布时间',
                          versionInfo['publishTime'] ?? '-',
                        ),
                        SizedBox(height: 12.h),
                        _buildInfoRow(
                          '文件大小',
                          versionInfo['fileSizeText'] ?? '-',
                        ),
                        if (versionInfo['isForceUpdate'] == 1) ...[
                          SizedBox(height: 12.h),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 8.w,
                              vertical: 4.h,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFEF2F2),
                              borderRadius: BorderRadius.circular(4.r),
                            ),
                            child: Text(
                              '强制更新',
                              style: TextStyle(
                                fontSize: 12.sp,
                                color: const Color(0xFFEF4444),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 70.w,
          child: Text(
            label,
            style: TextStyle(fontSize: 14.sp, color: const Color(0xFF999999)),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(fontSize: 14.sp, color: const Color(0xFF333333)),
          ),
        ),
      ],
    );
  }

  String _getPlatformText(dynamic platform) {
    if (platform == null) return '-';
    switch (platform.toString()) {
      case '1':
        return 'Android';
      case '2':
        return 'iOS';
      case '3':
        return 'Web';
      default:
        return platform.toString();
    }
  }
}
