import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/document_learn_controller.dart';

class DocumentLearnView extends StatelessWidget {
  const DocumentLearnView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<DocumentLearnController>();

    return Scaffold(
      backgroundColor: Colors.white,
      body: Obx(() {
        // 显示加载状态
        if (controller.isLoading.value || controller.pdfUrl.value.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF667EEA)),
                ),
                SizedBox(height: 24),
                Text(
                  '正在加载课程...',
                  style: TextStyle(fontSize: 16, color: Color(0xFF666666)),
                ),
              ],
            ),
          );
        }

        // PDF URL 已准备好，等待跳转
        return const Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF667EEA)),
          ),
        );
      }),
    );
  }
}
