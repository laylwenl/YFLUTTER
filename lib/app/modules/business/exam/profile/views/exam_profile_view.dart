import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../core/constants/app_constants.dart';
import '../../../../../widgets/index.dart';
import '../controllers/exam_profile_controller.dart';
import '../widgets/user_info_card.dart';
import '../widgets/statistics_card.dart';
import '../widgets/recent_learning_card.dart';
import '../widgets/exam_list_card.dart';

class ExamProfileView extends GetView<ExamProfileController> {
  const ExamProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FF),
      appBar: const CommonAppBar(title: '我的', showLeading: false),
      body: RefreshIndicator(
        onRefresh: controller.fetchData,
        color: const Color(0xFF3C9CFF),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(AppConstants.spacingMedium),
          child: Column(
            children: [
              const UserInfoCard(),
              const SizedBox(height: AppConstants.spacingMedium),
              Obx(
                () => StatisticsCard(statistics: controller.statistics.value),
              ),
              const SizedBox(height: AppConstants.spacingMedium),
              Obx(
                () => RecentLearningCard(
                  lastLearningCourse: controller.lastLearningCourse.value,
                ),
              ),
              const SizedBox(height: AppConstants.spacingMedium),
              Obx(
                () => ExamListCard(
                  examList: controller.examList.toList(),
                  onMoreTap: controller.goToExamList,
                  onExamTap: controller.goToExamDetail,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
