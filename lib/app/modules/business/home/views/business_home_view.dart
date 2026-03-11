import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/business_home_controller.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../widgets/index.dart';

class BusinessHomeView extends GetView<BusinessHomeController> {
  const BusinessHomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // 背景图片 - 占满整个屏幕
          Positioned.fill(
            child: Image.asset('assets/images/bg.png', fit: BoxFit.cover),
          ),
          // 内容区域
          SafeArea(
            child: Column(
              children: [
                _buildHeader(context),
                Expanded(child: _buildContent(context)),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomNav(context),
    );
  }

  /// 构建顶部 Header
  Widget _buildHeader(BuildContext context) {
    return const HeaderSimple();
  }

  /// 构建主内容区域
  Widget _buildContent(BuildContext context) {
    return SingleChildScrollView(
      child: Column(children: [_buildModuleCard(context)]),
    );
  }

  /// 构建功能模块卡片
  Widget _buildModuleCard(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(AppConstants.spacingMedium),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 标题
          Padding(
            padding: EdgeInsets.only(
              left: AppConstants.spacingMedium,
              bottom: AppConstants.spacingMedium,
            ),
            child: SectionTitle(title: '功能模块'),
          ),
          // 模块网格 (2x2)
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: AppConstants.spacingMedium,
              crossAxisSpacing: AppConstants.spacingMedium,
              childAspectRatio: 1.1,
            ),
            itemCount: controller.modules.length,
            itemBuilder: (context, index) {
              final module = controller.modules[index];
              return _buildModuleItem(context, module);
            },
          ),
        ],
      ),
    );
  }

  /// 构建模块项
  Widget _buildModuleItem(BuildContext context, ModuleItem module) {
    // 根据 iconClass 选择图标
    IconData iconData;
    switch (module.iconClass) {
      case 'supplier':
        iconData = Icons.person_outline;
        break;
      case 'food':
        iconData = Icons.restaurant_outlined;
        break;
      case 'purchase':
        iconData = Icons.list_alt_outlined;
        break;
      case 'training':
        iconData = Icons.school_outlined;
        break;
      default:
        iconData = Icons.apps;
    }

    // 解析颜色
    final color = Color(
      int.parse(module.iconColor.substring(1), radix: 16) + 0xFF000000,
    );

    return InkWell(
      onTap: () => controller.handleModuleClick(module),
      borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
      child: Container(
        padding: EdgeInsets.all(AppConstants.spacingMedium),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 12,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // 图标容器
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: color, width: 2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(iconData, color: color, size: 28),
            ),
            SizedBox(height: AppConstants.spacingSmall),
            // 标题
            Text(
              module.label,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: AppConstants.spacingXSmall),
            // 描述
            Text(
              module.description,
              style: TextStyle(fontSize: 12, color: const Color(0xFF666666)),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  /// 构建底部导航栏
  Widget _buildBottomNav(BuildContext context) {
    return Obx(
      () => CommonBottomNav(
        currentIndex: controller.currentTabIndex.value,
        onTap: controller.changeTab,
      ),
    );
  }
}
