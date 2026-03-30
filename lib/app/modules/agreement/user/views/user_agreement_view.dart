import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_html/flutter_html.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../widgets/index.dart';
import '../controllers/user_agreement_controller.dart';
import '../../../../core/utils/toast_util.dart';

class UserAgreementView extends GetView<UserAgreementController> {
  const UserAgreementView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CommonAppBar(title: '用户协议'),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF3C9CFF)),
            ),
          );
        }

        if (controller.hasError.value) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 64, color: Color(0xFFCCCCCC)),
                const SizedBox(height: 16),
                const Text(
                  '加载失败，请稍后重试',
                  style: TextStyle(fontSize: 14, color: Color(0xFF999999)),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: controller.fetchAgreement,
                  child: const Text('重新加载'),
                ),
              ],
            ),
          );
        }

        final agreement = controller.agreement.value;
        if (agreement == null) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.inbox_outlined, size: 64, color: Color(0xFFCCCCCC)),
                SizedBox(height: 16),
                Text(
                  '暂无数据',
                  style: TextStyle(fontSize: 14, color: Color(0xFF999999)),
                ),
              ],
            ),
          );
        }

        return SingleChildScrollView(
          child: Container(
            margin: const EdgeInsets.all(AppConstants.spacingMedium),
            padding: const EdgeInsets.all(AppConstants.spacingMedium),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
            ),
            child: Html(
              data: agreement.content,
              style: {
                'body': Style(
                  fontSize: FontSize(14),
                  lineHeight: const LineHeight(1.8),
                  color: const Color(0xFF323233),
                  margin: Margins.zero,
                  padding: HtmlPaddings.zero,
                ),
                'p': Style(
                  margin: Margins.symmetric(vertical: 8),
                  lineHeight: const LineHeight(1.8),
                ),
                'h1, h2, h3, h4, h5, h6': Style(
                  margin: Margins.only(top: 12, bottom: 8),
                  fontWeight: FontWeight.w600,
                ),
                'ul, ol': Style(
                  margin: Margins.symmetric(vertical: 8),
                  padding: HtmlPaddings.only(left: 20),
                ),
                'li': Style(margin: Margins.symmetric(vertical: 4)),
                'img': Style(
                  width: Width(double.infinity),
                  margin: Margins.symmetric(vertical: 8),
                ),
                'a': Style(
                  color: const Color(0xFF3C9CFF),
                  textDecoration: TextDecoration.underline,
                ),
              },
              onLinkTap: (url, attributes, element) {
                if (url != null) {
                  ToastUtil.info('链接跳转功能开发中');
                }
              },
            ),
          ),
        );
      }),
    );
  }
}
