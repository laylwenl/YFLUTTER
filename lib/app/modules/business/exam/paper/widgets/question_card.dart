import 'package:flutter/material.dart';
import '../../../../../core/constants/app_constants.dart';
import '../../../../../data/models/exam/exam_paper_model.dart';

class QuestionCard extends StatelessWidget {

  const QuestionCard({
    required this.question, required this.currentIndex, required this.totalQuestions, required this.currentAnswer, required this.onSelect, required this.onEssayInput, super.key,
    this.onPrev,
    this.onNext,
  });
  final QuestionItem question;
  final int currentIndex;
  final int totalQuestions;
  final List<String> currentAnswer;
  final Function(QuestionOption, QuestionItem) onSelect;
  final Function(String, int) onEssayInput;
  final VoidCallback? onPrev;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final type = _normalizeType(question);
    final options = _getOptions(question);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppConstants.spacingMedium),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: AppConstants.spacingMedium,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(AppConstants.spacingMedium),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 题目头部
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppConstants.spacingMedium,
                      vertical: AppConstants.spacingSmall,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE7F0FF),
                      borderRadius: BorderRadius.circular(
                        AppConstants.spacingMedium,
                      ),
                    ),
                    child: Text(
                      question.questionTypeName,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF1F3B77),
                      ),
                    ),
                  ),
                  if (question.score != null) ...[
                    const SizedBox(width: AppConstants.spacingSmall),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppConstants.spacingMedium,
                        vertical: AppConstants.spacingSmall,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF4F4F5),
                        borderRadius: BorderRadius.circular(
                          AppConstants.spacingMedium,
                        ),
                      ),
                      child: Text(
                        '${question.score}分',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF4B5563),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              Text(
                '${currentIndex + 1}/$totalQuestions',
                style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
              ),
            ],
          ),

          const SizedBox(height: AppConstants.spacingMedium),

          // 题目内容
          Text(
            question.questionContent,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Color(0xFF111827),
              height: 1.6,
            ),
          ),

          const SizedBox(height: AppConstants.spacingMedium),

          // 选项或输入框
          if (type != 'essay')
            ...options.map((option) => _buildOption(option))
          else
            _buildEssayInput(),

          const SizedBox(height: AppConstants.spacingMedium),

          // 上一题/下一题按钮
          Row(
            children: [
              if (onPrev != null)
                Expanded(
                  child: OutlinedButton(
                    onPressed: onPrev,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF1D4ED8),
                      backgroundColor: const Color(0xFFF7FAFF),
                      side: const BorderSide(color: Color(0xFFCFE0FF)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppConstants.spacingMedium,
                        ),
                      ),
                    ),
                    child: const Text(
                      '上一题',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              if (onPrev != null && onNext != null)
                const SizedBox(width: AppConstants.spacingSmall),
              if (onNext != null)
                Expanded(
                  child: ElevatedButton(
                    onPressed: onNext,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF3C9CFF),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppConstants.spacingMedium,
                        ),
                      ),
                    ),
                    child: const Text(
                      '下一题',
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
    );
  }

  Widget _buildOption(QuestionOption option) {
    final key = option.id.toString();
    final isSelected = currentAnswer.contains(key);

    return GestureDetector(
      onTap: () => onSelect(option, question),
      child: Container(
        margin: const EdgeInsets.only(bottom: AppConstants.spacingSmall),
        padding: const EdgeInsets.symmetric(
          horizontal: AppConstants.spacingMedium,
          vertical: AppConstants.spacingMedium,
        ),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFE0EDFF) : const Color(0xFFF8FAFC),
          border: Border.all(
            color: isSelected
                ? const Color(0xFFBAD3FF)
                : const Color(0xFFE5E7EB),
            width: 1,
          ),
          borderRadius: BorderRadius.circular(AppConstants.spacingMedium),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${option.optionCode}.',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: isSelected
                    ? const Color(0xFF1D4ED8)
                    : const Color(0xFF2563EB),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                option.optionContent,
                style: TextStyle(
                  fontSize: 14,
                  color: isSelected
                      ? const Color(0xFF1D4ED8)
                      : const Color(0xFF1F2937),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEssayInput() {
    final controller = TextEditingController(
      text: currentAnswer.isNotEmpty ? currentAnswer[0] : '',
    );

    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingMedium),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(AppConstants.spacingMedium),
      ),
      child: TextField(
        controller: controller,
        maxLines: 10,
        maxLength: 1000,
        decoration: const InputDecoration(
          hintText: '请输入您的答案...',
          border: InputBorder.none,
          hintStyle: TextStyle(fontSize: 14, color: Color(0xFF9CA3AF)),
        ),
        style: const TextStyle(fontSize: 14, color: Color(0xFF1F2937)),
        onChanged: (value) => onEssayInput(value, question.questionId),
      ),
    );
  }

  String _normalizeType(QuestionItem q) {
    final type = q.questionType.toLowerCase();
    final name = q.questionTypeName;
    if (type.contains('multi') || name.contains('多选')) return 'multi';
    if (type.contains('judge') || name.contains('判断')) return 'judge';
    if (type.contains('essay') ||
        type.contains('text') ||
        name.contains('简述') ||
        name.contains('问答')) {
      return 'essay';
    }
    return 'single';
  }

  List<QuestionOption> _getOptions(QuestionItem q) {
    if (q.options.isNotEmpty) return q.options;
    if (_normalizeType(q) == 'judge') {
      return [
        QuestionOption(
          id: 1,
          optionCode: 'A',
          optionContent: '正确',
          isCorrect: 0,
        ),
        QuestionOption(
          id: 2,
          optionCode: 'B',
          optionContent: '错误',
          isCorrect: 0,
        ),
      ];
    }
    return [];
  }
}
