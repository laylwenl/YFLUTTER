import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../course/views/exam_course_view.dart';
import '../../test/views/exam_test_view.dart';
import '../../profile/views/exam_profile_view.dart';
import '../../widgets/exam_bottom_nav.dart';
import '../controllers/exam_main_controller.dart';

/// 考试系统主容器 - 管理三个页面的导航
class ExamMainView extends GetView<ExamMainController> {
  const ExamMainView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Obx(
        () => IndexedStack(
          index: controller.currentIndex.value,
          children: const [ExamCourseView(), ExamTestView(), ExamProfileView()],
        ),
      ),
      bottomNavigationBar: Obx(
        () => ExamBottomNav(
          currentIndex: controller.currentIndex.value,
          onTap: controller.changeTab,
        ),
      ),
    );
  }
}
