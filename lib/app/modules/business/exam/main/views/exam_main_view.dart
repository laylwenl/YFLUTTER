import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../../widgets/common_bottom_nav/common_bottom_nav.dart';
import '../../course/views/exam_course_view.dart';
import '../../profile/views/exam_profile_view.dart';
import '../../test/views/exam_test_view.dart';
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
        () => CommonBottomNav(
          currentIndex: controller.currentIndex.value,
          onTap: controller.changeTab,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.school_outlined),
              activeIcon: Icon(Icons.school),
              label: '课程',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.assignment_outlined),
              activeIcon: Icon(Icons.assignment),
              label: '考试',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              activeIcon: Icon(Icons.person),
              label: '我的',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.exit_to_app_outlined),
              activeIcon: Icon(Icons.exit_to_app),
              label: '退出',
            ),
          ],
        ),
      ),
    );
  }
}
