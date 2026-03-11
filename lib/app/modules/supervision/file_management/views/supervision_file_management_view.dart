import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:bruno/bruno.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../widgets/index.dart';
import '../controllers/supervision_file_management_controller.dart';

class SupervisionFileManagementView
    extends GetView<SupervisionFileManagementController> {
  const SupervisionFileManagementView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: CommonAppBar(title: '文件管理'),
      body: Column(
        children: [
          _buildSearchAndFilterSection(),
          _buildTabsSection(),
          Expanded(child: _buildFileList()),
        ],
      ),
      bottomNavigationBar: _buildBottomBar(),
    );
  }

  /// 搜索和筛选区域
  Widget _buildSearchAndFilterSection() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(AppConstants.spacingMedium),
      child: Row(
        children: [
          // 搜索框
          Expanded(
            child: Container(
              height: 40,
              decoration: BoxDecoration(
                color: const Color(0xFFF5F5F5),
                borderRadius: BorderRadius.circular(20),
              ),
              child: TextField(
                onChanged: (value) {
                  controller.fileName.value = value;
                  controller.handleSearch();
                },
                decoration: const InputDecoration(
                  hintText: '搜索文件名',
                  hintStyle: TextStyle(fontSize: 14, color: Color(0xFF999999)),
                  prefixIcon: Icon(Icons.search, color: Color(0xFF999999)),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 10),
                ),
                style: const TextStyle(fontSize: 14),
              ),
            ),
          ),
          const SizedBox(width: AppConstants.spacingMedium),
          // 筛选按钮
          _buildFilterButton(),
        ],
      ),
    );
  }

  Widget _buildFilterButton() {
    return Obx(() {
      final hasFilter =
          controller.officerName.value.isNotEmpty ||
          controller.badgeNumber.value.isNotEmpty ||
          controller.deviceId.value.isNotEmpty;

      return GestureDetector(
        onTap: _showMoreFilters,
        child: Container(
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: const Color(0xFFF5F5F5),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              Icon(
                Icons.filter_list,
                color: hasFilter
                    ? const Color(0xFF3C9CFF)
                    : const Color(0xFF666666),
                size: 20,
              ),
              const SizedBox(width: 4),
              Text(
                '筛选',
                style: TextStyle(
                  fontSize: 14,
                  color: hasFilter
                      ? const Color(0xFF3C9CFF)
                      : const Color(0xFF666666),
                ),
              ),
              if (hasFilter)
                Container(
                  margin: const EdgeInsets.only(left: 4),
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFF4D4F),
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
        ),
      );
    });
  }

  /// 显示更多筛选弹窗
  void _showMoreFilters() {
    final officerNameController = TextEditingController(
      text: controller.officerName.value,
    );
    final badgeNumberController = TextEditingController(
      text: controller.badgeNumber.value,
    );
    final deviceIdController = TextEditingController(
      text: controller.deviceId.value,
    );

    Get.bottomSheet(
      Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(16.r),
            topRight: Radius.circular(16.r),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 标题栏
            Container(
              padding: EdgeInsets.all(16.w),
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: Color(0xFFF0F0F0), width: 1),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '更多筛选',
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF333333),
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      controller.officerName.value = '';
                      controller.badgeNumber.value = '';
                      controller.deviceId.value = '';
                      officerNameController.clear();
                      badgeNumberController.clear();
                      deviceIdController.clear();
                    },
                    child: Text(
                      '重置',
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: const Color(0xFF1890FF),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // 筛选项
            Padding(
              padding: EdgeInsets.all(16.w),
              child: Column(
                children: [
                  _buildFilterInput(
                    label: '执法人员',
                    controller: officerNameController,
                    hint: '请输入执法人员姓名',
                  ),
                  SizedBox(height: 16.h),
                  _buildFilterInput(
                    label: '警号',
                    controller: badgeNumberController,
                    hint: '请输入警号',
                  ),
                  SizedBox(height: 16.h),
                  _buildFilterInput(
                    label: '设备ID',
                    controller: deviceIdController,
                    hint: '请输入设备ID',
                  ),
                ],
              ),
            ),
            // 按钮
            Padding(
              padding: EdgeInsets.all(16.w),
              child: Row(
                children: [
                  Expanded(
                    child: BrnBigOutlineButton(
                      title: '取消',
                      onTap: () => Get.back(),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: BrnBigMainButton(
                      title: '确定',
                      onTap: () {
                        controller.officerName.value =
                            officerNameController.text;
                        controller.badgeNumber.value =
                            badgeNumberController.text;
                        controller.deviceId.value = deviceIdController.text;
                        controller.handleSearch();
                        Get.back();
                      },
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: MediaQuery.of(Get.context!).padding.bottom),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  /// 筛选输入框
  Widget _buildFilterInput({
    required String label,
    required TextEditingController controller,
    required String hint,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14.sp,
            color: const Color(0xFF666666),
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 8.h),
        Container(
          height: 40.h,
          decoration: BoxDecoration(
            color: const Color(0xFFF5F5F5),
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: TextField(
            controller: controller,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(
                fontSize: 14.sp,
                color: const Color(0xFF999999),
              ),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 12.w,
                vertical: 10.h,
              ),
            ),
            style: TextStyle(fontSize: 14.sp),
          ),
        ),
      ],
    );
  }

  /// Tabs 区域（文件类型切换）
  Widget _buildTabsSection() {
    final tabs = [
      {'label': '全部', 'value': ''},
      {'label': '视频', 'value': 'video'},
      {'label': '图片', 'value': 'image'},
      {'label': '音频', 'value': 'audio'},
    ];

    return Container(
      color: Colors.white,
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
      margin: EdgeInsets.only(top: 8.h),
      child: Obx(
        () => Row(
          children: tabs.map((tab) {
            final isActive = controller.fileCategory.value == tab['value'];
            return Expanded(
              child: GestureDetector(
                onTap: () => controller.changeFileType(tab['value'] as String),
                child: Container(
                  height: 36.h,
                  margin: EdgeInsets.symmetric(horizontal: 4.w),
                  decoration: BoxDecoration(
                    color: isActive ? const Color(0xFF1890FF) : Colors.white,
                    borderRadius: BorderRadius.circular(8.r),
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
      if (controller.loading.value && controller.fileList.isEmpty) {
        return const Center(child: CircularProgressIndicator());
      }

      if (controller.fileList.isEmpty) {
        return _buildEmptyState();
      }

      return NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          if (notification is ScrollEndNotification &&
              notification.metrics.extentAfter < 200) {
            controller.loadMore();
          }
          return false;
        },
        child: ListView.builder(
          padding: EdgeInsets.all(12.w),
          itemCount: controller.fileList.length,
          itemBuilder: (context, index) {
            final item = controller.fileList[index];
            return _buildFileItem(item);
          },
        ),
      );
    });
  }

  /// 文件项
  Widget _buildFileItem(item) {
    return Obx(() {
      final isBatchMode = controller.isBatchMode.value;
      final isSelected = controller.selectedIds.contains(item.id);

      return Container(
        margin: EdgeInsets.only(bottom: 12.h),
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // 多选框
            if (isBatchMode)
              GestureDetector(
                onTap: () => controller.toggleSelect(item.id),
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
                    color: isSelected ? const Color(0xFF1890FF) : Colors.white,
                  ),
                  child: isSelected
                      ? const Icon(Icons.check, size: 14, color: Colors.white)
                      : null,
                ),
              ),

            // 文件图标
            _buildFileIcon(item.fileCategory),
            SizedBox(width: 12.w),

            // 文件信息
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.fileName,
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF333333),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    '${item.officerName} ${item.badgeNumber}',
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: const Color(0xFF999999),
                    ),
                  ),
                  Text(
                    item.orgName,
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: const Color(0xFF999999),
                    ),
                  ),
                  Text(
                    item.uploadTime,
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: const Color(0xFF999999),
                    ),
                  ),
                ],
              ),
            ),

            // 操作按钮
            if (!isBatchMode) _buildActionButtons(item),
          ],
        ),
      );
    });
  }

  /// 文件图标
  Widget _buildFileIcon(String type) {
    Color bgColor;
    Color iconColor;
    IconData icon;

    switch (type) {
      case 'video':
        bgColor = const Color(0xFFFFE5E5);
        iconColor = const Color(0xFFFF4D4F);
        icon = Icons.videocam;
        break;
      case 'image':
        bgColor = const Color(0xFFFFF7E6);
        iconColor = const Color(0xFFFFA500);
        icon = Icons.image;
        break;
      case 'audio':
        bgColor = const Color(0xFFE6F7FF);
        iconColor = const Color(0xFF52C41A);
        icon = Icons.audiotrack;
        break;
      default:
        bgColor = const Color(0xFFF0F0F0);
        iconColor = const Color(0xFF999999);
        icon = Icons.insert_drive_file;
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

  /// 操作按钮
  Widget _buildActionButtons(item) {
    return Column(
      children: [
        _buildActionButton(
          icon: Icons.visibility,
          color: const Color(0xFF1890FF),
          onTap: () => controller.handlePreview(item),
        ),
        SizedBox(height: 8.h),
        _buildActionButton(
          icon: Icons.download,
          color: const Color(0xFF52C41A),
          onTap: () => controller.handleDownload(item),
        ),
        SizedBox(height: 8.h),
        _buildActionButton(
          icon: Icons.delete,
          color: const Color(0xFFFF4D4F),
          onTap: () => controller.handleDelete(item),
        ),
      ],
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
          Text(
            '暂无文件',
            style: TextStyle(fontSize: 16.sp, color: const Color(0xFF999999)),
          ),
          SizedBox(height: 8.h),
          Text(
            '执法文件会自动上传到这里',
            style: TextStyle(fontSize: 12.sp, color: const Color(0xFFBBBBBB)),
          ),
        ],
      ),
    );
  }

  /// 底部操作栏
  Widget _buildBottomBar() {
    return Obx(() {
      if (controller.fileList.isEmpty) return const SizedBox.shrink();

      final isBatchMode = controller.isBatchMode.value;

      return Container(
        height: 56.h,
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(
            top: BorderSide(color: const Color(0xFFF0F0F0), width: 1),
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
            icon: Icons.delete,
            label: '删除(${controller.selectedIds.length})',
            onTap: controller.handleBatchDelete,
            enabled: controller.selectedIds.isNotEmpty,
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
