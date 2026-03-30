import 'package:flutter/material.dart';
import '../../../../../core/constants/app_constants.dart';

/// 考试确认底部弹出框
class ExamConfirmBottomSheet extends StatelessWidget {

  const ExamConfirmBottomSheet({
    required this.attemptNo, required this.remainingAttempts, required this.onConfirm, super.key,
  });
  final int attemptNo;
  final int remainingAttempts;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.spacingLarge),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 标题
              const Text(
                '确认开始考试',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1F2937),
                ),
              ),

              const SizedBox(height: AppConstants.spacingLarge),

              // 考试次数和机会信息
              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: const TextStyle(
                    fontSize: 15,
                    color: Color(0xFF4B5563),
                    height: 1.5,
                  ),
                  children: [
                    const TextSpan(text: '这是您的第 '),
                    TextSpan(
                      text: '$attemptNo',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF3C9CFF),
                      ),
                    ),
                    const TextSpan(text: ' 次考试，剩余 '),
                    TextSpan(
                      text: '$remainingAttempts',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: remainingAttempts > 0
                            ? const Color(0xFF22C55E)
                            : const Color(0xFFEF4444),
                      ),
                    ),
                    const TextSpan(text: ' 次补考机会'),
                  ],
                ),
              ),

              const SizedBox(height: AppConstants.spacingLarge),

              // 提示信息
              Container(
                padding: const EdgeInsets.all(AppConstants.spacingMedium),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF2F2),
                  borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildWarningItem('• 点击"确认开始"后立即开始计时，请合理安排答题时间'),
                    const SizedBox(height: 6),
                    _buildWarningItem('• 考试过程中请勿切换应用或退出，否则将强制交卷'),
                    const SizedBox(height: 6),
                    _buildWarningItem('• 请确保网络连接稳定，避免因网络问题影响考试'),
                    const SizedBox(height: 6),
                    _buildWarningItem('• 请独立完成考试，保持诚信，违规行为将被记录'),
                  ],
                ),
              ),

              const SizedBox(height: AppConstants.spacingLarge),

              // 按钮组
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF6B7280),
                        side: const BorderSide(color: Color(0xFFD1D5DB)),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            AppConstants.radiusSmall,
                          ),
                        ),
                      ),
                      child: const Text(
                        '我再看看',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppConstants.spacingSmall),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        onConfirm();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF3C9CFF),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            AppConstants.radiusSmall,
                          ),
                        ),
                      ),
                      child: const Text(
                        '确认开始',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWarningItem(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 13,
        color: Color(0xFFDC2626),
        height: 1.5,
      ),
    );
  }

  /// 显示底部弹出框
  static Future<void> show(
    BuildContext context, {
    required int attemptNo,
    required int remainingAttempts,
    required VoidCallback onConfirm,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ExamConfirmBottomSheet(
        attemptNo: attemptNo,
        remainingAttempts: remainingAttempts,
        onConfirm: onConfirm,
      ),
    );
  }
}
