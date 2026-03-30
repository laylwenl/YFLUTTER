import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../core/constants/app_constants.dart';
import '../../../../../widgets/index.dart';
import '../controllers/exam_guide_controller.dart';

class ExamGuideView extends GetView<ExamGuideController> {
  const ExamGuideView({super.key});

  @override
  Widget build(BuildContext context) {
    // 启动引导
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.startGuide(context);
    });

    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          controller.guide.dispose();
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF7F9FF),
        appBar: const CommonAppBar(title: '培训考试系统', showLeading: false),
        body: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppConstants.radiusMedium),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 欢迎区域
                    _buildWelcomeSection(),
                    const SizedBox(height: AppConstants.radiusMedium),

                    // 功能介绍卡片
                    _buildFeatureCard(
                      key: controller.guide.keys[0],
                      icon: Icons.school_outlined,
                      title: '培训课程',
                      description: '丰富的在线培训课程，随时随地学习食品安全知识',
                      color: const Color(0xFF3C9CFF),
                    ),
                    const SizedBox(height: AppConstants.spacingMedium),

                    _buildFeatureCard(
                      key: controller.guide.keys[1],
                      icon: Icons.trending_up_outlined,
                      title: '学习进度',
                      description: '实时跟踪学习进度，掌握学习情况',
                      color: const Color(0xFF10B981),
                    ),
                    const SizedBox(height: AppConstants.spacingMedium),

                    _buildFeatureCard(
                      key: controller.guide.keys[2],
                      icon: Icons.assignment_outlined,
                      title: '考试中心',
                      description: '完成培训后参加考试，获取从业资格证书',
                      color: const Color(0xFFF59E0B),
                    ),
                    const SizedBox(height: AppConstants.spacingMedium),

                    _buildFeatureCard(
                      key: controller.guide.keys[3],
                      icon: Icons.person_outline,
                      title: '个人中心',
                      description: '查看学习记录、考试成绩和证书管理',
                      color: const Color(0xFF8B5CF6),
                    ),
                  ],
                ),
              ),
            ),
            // 吸底按钮
            _buildBottomButton(),
          ],
        ),
      ),
    );
  }

  /// 构建欢迎区域
  Widget _buildWelcomeSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppConstants.radiusMedium),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF3C9CFF), Color(0xFF2563EB)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.waving_hand, size: 48, color: Colors.white),
          SizedBox(height: AppConstants.radiusMedium),
          Text(
            '欢迎使用培训考试系统',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          SizedBox(height: AppConstants.radiusMedium),
          Text(
            '提升食品安全知识，保障从业资质',
            style: TextStyle(fontSize: 14, color: Colors.white70),
          ),
        ],
      ),
    );
  }

  /// 构建功能卡片
  Widget _buildFeatureCard({
    required Key key,
    required IconData icon,
    required String title,
    required String description,
    required Color color,
  }) {
    return Container(
      key: key,
      padding: const EdgeInsets.all(AppConstants.spacingMedium),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppConstants.spacingMedium),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: AppConstants.spacingMedium),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF333333),
                  ),
                ),
                const SizedBox(height: AppConstants.spacingMedium),
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF666666),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// 构建吸底按钮
  Widget _buildBottomButton() {
    return Container(
      padding: const EdgeInsets.all(AppConstants.radiusMedium),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: controller.startLearning,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF3C9CFF),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
              ),
            ),
            child: const Text(
              '开始学习',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ),
    );
  }
}
