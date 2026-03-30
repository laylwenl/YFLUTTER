import 'dart:async';
import 'package:bruno/bruno.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../controllers/app_controller.dart';
import '../../../../../routes/app_pages.dart';

class ExamGuideController extends GetxController {
  final AppController _appController = Get.find<AppController>();

  late BrnGuide guide;

  @override
  void onInit() {
    super.onInit();
    _initGuide();
  }

  /// 初始化引导
  void _initGuide() {
    guide = BrnGuide(
      stepCount: 4,
      introMode: GuideMode.force,
      widgetBuilder: StepWidgetBuilder.useDefaultTheme(
        showClose: false,
        tipInfo: [
          BrnTipInfoBean('培训课程', '这里展示所有可学习的培训课程，点击即可开始学习', ''),
          BrnTipInfoBean('学习进度', '查看您的学习进度和已完成的课程', ''),
          BrnTipInfoBean('考试中心', '完成课程学习后，可以参加考试获取证书', ''),
          BrnTipInfoBean('个人中心', '查看您的学习记录、考试成绩和证书', ''),
        ],
      ),
    );
  }

  /// 开始引导
  void startGuide(BuildContext context) {
    Timer(const Duration(milliseconds: 300), () {
      guide.start(context);
    });
  }

  /// 开始学习
  void startLearning() {
    guide.dispose();
    _markGuideAsVisited();
    Get.offNamed(Routes.EXAM_HOME);
  }

  /// 标记引导页已访问
  void _markGuideAsVisited() {
    _appController.setExamGuideVisited(true);
  }

  @override
  void onClose() {
    guide.dispose();
    super.onClose();
  }
}
