import 'package:bruno/bruno.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../controllers/app_controller.dart';
import '../../../controllers/auth_controller.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/app_logger.dart';
import '../../../core/utils/toast_util.dart';
import '../../../data/providers/user_provider.dart';
import '../../../routes/app_pages.dart';
import '../../../widgets/index.dart';
import '../../../widgets/common_picker/common_single_picker.dart';

/// 我的页面控制器
class MeController extends GetxController with BottomNavMixin {
  final AuthController authController = Get.find<AuthController>();
  final AppController appController = Get.find<AppController>();
  final UserProvider _userProvider = UserProvider();

  final isLoading = false.obs;
  final showUpdateModal = false.obs;
  final showQrModal = false.obs;
  final updateInfo = Rx<Map<String, dynamic>?>(null);
  final qrUrl = ''.obs;

  @override
  void onInit() {
    super.onInit();
    // 设置当前索引为"我的"页面
    currentTabIndex.value = 1;
  }

  /// 获取关怀模式开关状态
  bool get careMode => appController.careMode.value;

  /// 设置关怀模式
  Future<void> setCareMode(bool value) async {
    await appController.setCareMode(value);
  }

  /// 获取字体大小级别
  int get fontSizeLevel => appController.fontSizeLevel.value;

  /// 获取字体大小描述
  String get fontSizeDescription => appController.fontSizeDescription;

  /// 设置字体大小级别
  Future<void> setFontSizeLevel(int level) async {
    await appController.setFontSizeLevel(level);
  }

  /// 显示字体大小设置选择器
  void showFontSizeDialog() {
    final options = [
      {'label': '小', 'value': 0},
      {'label': '中', 'value': 1},
      {'label': '大', 'value': 2},
      {'label': '特大', 'value': 3},
    ];

    CommonSinglePicker.show(
      context: Get.context!,
      title: '选择字体大小',
      options: options,
      selectedValue: fontSizeLevel,
      onConfirm: (value) async {
        await setFontSizeLevel(value as int);
        final label = options.firstWhere((opt) => opt['value'] == value)['label'];
        ToastUtil.success('字体大小已设置为：$label');
      },
    );
  }

  /// 修改密码
  void goToChangePassword() {
    Get.toNamed(Routes.CHANGE_PASSWORD);
  }

  /// 查看软件版本
  Future<void> checkVersion() async {
    try {
      isLoading.value = true;
      // getLatestAppInfo 已经自动解包了 data 字段
      final serverItem = await _userProvider.getLatestAppInfo(
        appCode: 'smart_food_safety_wisdom',
        platform: '1',
      );

      updateInfo.value = serverItem;
      showUpdateModal.value = true;
    } catch (e, stackTrace) {
      AppLogger.e('获取版本信息失败: $e', error: e, stackTrace: stackTrace);
      ToastUtil.error('获取版本信息失败');
    } finally {
      isLoading.value = false;
    }
  }

  /// 查看企业二维码
  void showEnterpriseQr() {
    ToastUtil.info('企业二维码功能开发中');
  }

  /// 查看 APP 二维码
  Future<void> showAppQr() async {
    try {
      isLoading.value = true;
      // getLatestAppInfo 已经自动解包了 data 字段
      final serverItem = await _userProvider.getLatestAppInfo(
        appCode: 'smart_food_safety_wisdom',
        platform: '1',
      );

      // serverItem 是 Map<String, dynamic>
      final downloadUrl = serverItem['downloadUrl'];
      if (downloadUrl == null || downloadUrl.toString().isEmpty) {
        ToastUtil.info('未获取到下载地址');
        return;
      }

      qrUrl.value = downloadUrl.toString();
      showQrModal.value = true;
    } catch (e, stackTrace) {
      AppLogger.e('获取二维码失败: $e', error: e, stackTrace: stackTrace);
      ToastUtil.error('获取二维码地址失败');
    } finally {
      isLoading.value = false;
    }
  }

  /// 退出登录
  void logout() {
    final dialogContext = Get.context!;
    BrnDialogManager.showConfirmDialog(
      dialogContext,
      title: '提示',
      message: '确定要退出登录吗？',
      cancel: '取消',
      confirm: '确定',
      onConfirm: () async {
        try {
          // 调用退出登录接口
          await authController.logoutWithoutNavigation();

          // 使用 rootNavigator 关闭对话框
          Navigator.of(dialogContext, rootNavigator: true).pop();

          // 等待一帧
          await Future.delayed(const Duration(milliseconds: 100));

          // 跳转到登录页
          Get.offAllNamed(AppConstants.routeLogin);

          ToastUtil.success('已退出登录');
        } catch (e) {
          // 如果失败,也关闭对话框
          Navigator.of(dialogContext, rootNavigator: true).pop();
          ToastUtil.error('退出登录失败: ${e.toString()}');
        }
      },
      onCancel: () {
        Navigator.of(dialogContext, rootNavigator: true).pop();
      },
    );
  }
}

