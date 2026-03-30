import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../widgets/index.dart';
import '../../../../data/models/enforcement_file.dart';
import '../controllers/supervision_enforcement_records_controller.dart';

class SupervisionEnforcementRecordsView
    extends GetView<SupervisionEnforcementRecordsController> {
  const SupervisionEnforcementRecordsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: const CommonAppBar(title: '执法记录'),
      body: Column(
        children: [
          _buildStatisticsCard(),
          _buildFilterTabs(),
          Expanded(child: _buildFileList()),
        ],
      ),
      bottomNavigationBar: _buildBottomBar(),
    );
  }

  /// 统计卡片
  Widget _buildStatisticsCard() {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.symmetric(vertical: 16.h),
      margin: EdgeInsets.only(bottom: 12.h),
      child: Obx(
        () => Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildStatItem('总文件', controller.totalCount.value),
            _buildStatItem('照片', controller.photoCount.value),
            _buildStatItem('视频', controller.videoCount.value),
            _buildStatItem('录音', controller.audioCount.value),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, int value) {
    return Column(
      children: [
        Text(
          value.toString(),
          style: TextStyle(
            fontSize: 24.sp,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF1890FF),
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          label,
          style: TextStyle(fontSize: 12.sp, color: const Color(0xFF666666)),
        ),
      ],
    );
  }

  /// 筛选标签
  Widget _buildFilterTabs() {
    final tabs = [
      {'label': '全部', 'value': 'all'},
      {'label': '照片', 'value': 'photo'},
      {'label': '视频', 'value': 'video'},
      {'label': '录音', 'value': 'audio'},
    ];

    return Container(
      color: Colors.white,
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
      margin: EdgeInsets.only(bottom: 12.h),
      child: Obx(
        () => Row(
          children: tabs.map((tab) {
            final isActive = controller.currentFilter.value == tab['value'];
            return Expanded(
              child: GestureDetector(
                onTap: () => controller.changeFilter(tab['value'] as String),
                child: Container(
                  height: 32.h,
                  margin: EdgeInsets.symmetric(horizontal: 4.w),
                  decoration: BoxDecoration(
                    color: isActive ? const Color(0xFF1890FF) : Colors.white,
                    borderRadius: BorderRadius.circular(6.r),
                    border: Border.all(
                      color: isActive
                          ? const Color(0xFF1890FF)
                          : const Color(0xFFE0E0E0),
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    tab['label'] as String,
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: isActive ? Colors.white : const Color(0xFF666666),
                      fontWeight: isActive
                          ? FontWeight.w600
                          : FontWeight.normal,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  /// 文件列表
  Widget _buildFileList() {
    return Obx(() {
      // 显示加载状态
      if (controller.loading.value) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(),
              SizedBox(height: 16.h),
              Text(
                '加载中...',
                style: TextStyle(
                  fontSize: 14.sp,
                  color: const Color(0xFF999999),
                ),
              ),
            ],
          ),
        );
      }

      final filteredFiles = controller.filteredFiles;

      if (filteredFiles.isEmpty) {
        return _buildEmptyState();
      }

      return ListView.builder(
        padding: EdgeInsets.symmetric(horizontal: 12.w),
        itemCount: filteredFiles.length,
        itemBuilder: (context, index) {
          final file = filteredFiles[index];
          return _buildFileItem(file);
        },
      );
    });
  }

  /// 文件项
  Widget _buildFileItem(EnforcementFileDisplay file) {
    return Obx(() {
      final isBatchMode = controller.isBatchMode.value;
      final isSelected = controller.selectedFiles.contains(file.id);

      return GestureDetector(
        // 只在非批量模式且是照片类型时才能点击预览
        onTap: (!isBatchMode && file.type == FileType.photo)
            ? () => controller.previewImage(file)
            : null,
        child: Container(
          margin: EdgeInsets.only(bottom: 12.h),
          padding: EdgeInsets.all(12.w),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8.r),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              // 多选框
              if (isBatchMode)
                GestureDetector(
                  onTap: () => controller.toggleSelect(file.id),
                  child: Container(
                    width: 22.w,
                    height: 22.w,
                    margin: EdgeInsets.only(right: 12.w),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected
                            ? const Color(0xFF1890FF)
                            : const Color(0xFFD9D9D9),
                        width: 2,
                      ),
                      color: isSelected
                          ? const Color(0xFF1890FF)
                          : Colors.white,
                    ),
                    child: isSelected
                        ? const Icon(Icons.check, size: 14, color: Colors.white)
                        : null,
                  ),
                ),

              // 文件图标
              _buildFileIcon(file.type),
              SizedBox(width: 12.w),

              // 文件信息
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      file.fileName,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF333333),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 4.h),
                    Row(
                      children: [
                        Text(
                          controller.formatFileSize(file.fileSize),
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: const Color(0xFF999999),
                          ),
                        ),
                        if (file.duration != null) ...[
                          SizedBox(width: 8.w),
                          Text(
                            controller.formatDuration(file.duration!),
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: const Color(0xFF999999),
                            ),
                          ),
                        ],
                      ],
                    ),
                    Text(
                      file.createTime,
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: const Color(0xFF999999),
                      ),
                    ),
                  ],
                ),
              ),

              // 操作按钮或状态
              if (!isBatchMode)
                Row(
                  children: [
                    // 上传状态或上传按钮
                    if (file.uploaded)
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8.w,
                          vertical: 4.h,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE6F7FF),
                          borderRadius: BorderRadius.circular(4.r),
                        ),
                        child: Text(
                          '已上传',
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: const Color(0xFF52C41A),
                          ),
                        ),
                      )
                    else
                      GestureDetector(
                        onTap: () => controller.uploadFile(file),
                        behavior: HitTestBehavior.opaque,
                        child: _buildActionButton(
                          icon: Icons.upload,
                          color: const Color(0xFF1890FF),
                          onTap: () => controller.uploadFile(file),
                        ),
                      ),
                    SizedBox(width: 8.w),
                    // 删除按钮（始终显示）
                    GestureDetector(
                      onTap: () => controller.deleteFile(file),
                      behavior: HitTestBehavior.opaque,
                      child: _buildActionButton(
                        icon: Icons.delete,
                        color: const Color(0xFFFF4D4F),
                        onTap: () => controller.deleteFile(file),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      );
    });
  }

  /// 文件图标
  Widget _buildFileIcon(FileType type) {
    Color bgColor;
    Color iconColor;
    IconData icon;

    switch (type) {
      case FileType.photo:
        bgColor = const Color(0xFFFFF7E6);
        iconColor = const Color(0xFFFFA500);
        icon = Icons.image;
        break;
      case FileType.video:
        bgColor = const Color(0xFFFFE5E5);
        iconColor = const Color(0xFFFF4D4F);
        icon = Icons.videocam;
        break;
      case FileType.audio:
        bgColor = const Color(0xFFE6F7FF);
        iconColor = const Color(0xFF52C41A);
        icon = Icons.audiotrack;
        break;
    }

    return Container(
      width: 48.w,
      height: 48.w,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Icon(icon, size: 24.sp, color: iconColor),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32.w,
        height: 32.w,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(4.r),
        ),
        child: Icon(icon, size: 18.sp, color: color),
      ),
    );
  }

  /// 空状态
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.folder_open, size: 80.sp, color: const Color(0xFFD9D9D9)),
          SizedBox(height: 16.h),
          Obx(
            () => Text(
              '暂无${_getFilterLabel()}记录',
              style: TextStyle(fontSize: 16.sp, color: const Color(0xFF999999)),
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            '开始执法后，文件会自动保存在这里',
            style: TextStyle(fontSize: 12.sp, color: const Color(0xFFBBBBBB)),
          ),
        ],
      ),
    );
  }

  String _getFilterLabel() {
    switch (controller.currentFilter.value) {
      case 'photo':
        return '照片';
      case 'video':
        return '视频';
      case 'audio':
        return '录音';
      default:
        return '';
    }
  }

  /// 底部操作栏
  Widget _buildBottomBar() {
    return Obx(() {
      if (controller.files.isEmpty) return const SizedBox.shrink();

      final isBatchMode = controller.isBatchMode.value;

      return Container(
        height: 56.h,
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(
            top: BorderSide(color: Color(0xFFF0F0F0), width: 1),
          ),
        ),
        child: Row(
          children: isBatchMode
              ? _buildBatchModeButtons()
              : _buildNormalModeButtons(),
        ),
      );
    });
  }

  /// 普通模式按钮
  List<Widget> _buildNormalModeButtons() {
    return [
      Expanded(
        child: _buildBottomButton(
          icon: Icons.checklist,
          label: '批量管理',
          onTap: controller.enterBatchMode,
        ),
      ),
      Expanded(
        child: _buildBottomButton(
          icon: Icons.delete_sweep,
          label: '清空记录',
          onTap: controller.clearAll,
        ),
      ),
    ];
  }

  /// 批量模式按钮
  List<Widget> _buildBatchModeButtons() {
    return [
      Expanded(
        child: Obx(
          () => _buildBottomButton(
            icon: controller.isAllSelected
                ? Icons.check_box
                : Icons.check_box_outline_blank,
            label: controller.isAllSelected ? '取消全选' : '全选',
            onTap: controller.toggleSelectAll,
          ),
        ),
      ),
      Expanded(
        child: Obx(
          () => _buildBottomButton(
            icon: Icons.upload,
            label: '上传(${controller.selectedFiles.length})',
            onTap: controller.batchUploadSelected,
            enabled: controller.selectedFiles.isNotEmpty,
          ),
        ),
      ),
      Expanded(
        child: Obx(
          () => _buildBottomButton(
            icon: Icons.delete,
            label: '删除(${controller.selectedFiles.length})',
            onTap: controller.batchDelete,
            enabled: controller.selectedFiles.isNotEmpty,
          ),
        ),
      ),
      Expanded(
        child: _buildBottomButton(
          icon: Icons.close,
          label: '取消',
          onTap: controller.exitBatchMode,
        ),
      ),
    ];
  }

  Widget _buildBottomButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool enabled = true,
  }) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        color: Colors.transparent,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 20.sp,
              color: enabled
                  ? const Color(0xFF666666)
                  : const Color(0xFFCCCCCC),
            ),
            SizedBox(height: 4.h),
            Text(
              label,
              style: TextStyle(
                fontSize: 12.sp,
                color: enabled
                    ? const Color(0xFF666666)
                    : const Color(0xFFCCCCCC),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
