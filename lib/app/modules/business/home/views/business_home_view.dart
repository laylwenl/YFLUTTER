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
      padding: const EdgeInsets.all(AppConstants.spacingMedium),
      child: Column(
        children: [
          _buildModuleCard(
            context,
            title: '溯源管理',
            modules: controller.archiveModules,
          ),
          const SizedBox(height: AppConstants.spacingXSmall),
          _buildModuleCard(
            context,
            title: '培训考试',
            modules: controller.trainingModules,
          ),
        ],
      ),
    );
  }

  /// 构建模块卡片
  Widget _buildModuleCard(
    BuildContext context, {
    required String title,
    required List<ModuleItem> modules,
  }) {
    if (modules.isEmpty) {
      return const SizedBox.shrink();
    }

    return Card(
      elevation: AppConstants.cardElevation,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacingSmall),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: AppConstants.spacingXSmall),
              child: SectionTitle(title: title),
            ),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                mainAxisSpacing: AppConstants.spacingSmall,
                crossAxisSpacing: AppConstants.spacingSmall,
                childAspectRatio: 0.85,
              ),
              itemCount: modules.length,
              itemBuilder: (context, index) {
                final module = modules[index];
                return _buildModuleItem(context, module);
              },
            ),
          ],
        ),
      ),
    );
  }

  /// 构建模块项
  Widget _buildModuleItem(BuildContext context, ModuleItem module) {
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

    return InkWell(
      onTap: () => controller.handleModuleClick(module),
      borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  const Color(0xFF6366F1).withValues(alpha: 0.14),
                  const Color(0xFF6366F1).withValues(alpha: 0.08),
                ],
              ),
              border: Border.all(
                color: const Color(0xFF6366F1).withValues(alpha: 0.2),
                width: 1,
              ),
              borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
            ),
            child: Icon(iconData, color: const Color(0xFF3B82F6), size: 28),
          ),
          Expanded(
            child: Center(
              child: Text(
                module.label,
                style: const TextStyle(fontSize: 12, color: Colors.black87),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ],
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
