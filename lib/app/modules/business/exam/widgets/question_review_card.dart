import 'package:flutter/material.dart';

/// 题目选项显示
class QuestionOptionDisplay {
  final String key;
  final String text;

  const QuestionOptionDisplay({required this.key, required this.text});
}

/// 选项状态枚举
enum OptionState { normal, correct, wrong, missed }

/// 错题卡片组件
class QuestionReviewCard extends StatefulWidget {
  final int order;
  final String typeLabel;
  final String scoreLabel;
  final String question;
  final List<QuestionOptionDisplay> options;
  final String userAnswer;
  final String correctAnswer;
  final String? analysis;
  final bool showDecoration;

  const QuestionReviewCard({
    super.key,
    required this.order,
    required this.typeLabel,
    required this.scoreLabel,
    required this.question,
    required this.options,
    required this.userAnswer,
    required this.correctAnswer,
    this.analysis,
    this.showDecoration = true,
  });

  @override
  State<QuestionReviewCard> createState() => _QuestionReviewCardState();
}

class _QuestionReviewCardState extends State<QuestionReviewCard> {
  bool _isAnalysisExpanded = false;

  Set<String> get _userAnswerSet => widget.userAnswer.split('').toSet();
  Set<String> get _correctAnswerSet => widget.correctAnswer.split('').toSet();

  String get _displayUserAnswer =>
      widget.userAnswer.isEmpty ? '--' : widget.userAnswer;
  String get _displayCorrectAnswer =>
      widget.correctAnswer.isEmpty ? '--' : widget.correctAnswer;

  OptionState _getOptionState(String key) {
    final isUser = _userAnswerSet.contains(key);
    final isCorrect = _correctAnswerSet.contains(key);

    if (isUser && isCorrect) return OptionState.correct;
    if (isUser && !isCorrect) return OptionState.wrong;
    if (!isUser && isCorrect) return OptionState.missed;
    return OptionState.normal;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: widget.showDecoration
          ? BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            )
          : null,
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          const SizedBox(height: 8),
          _buildQuestion(),
          const SizedBox(height: 8),
          _buildOptions(),
          const SizedBox(height: 8),
          _buildAnswers(),
          if (widget.analysis != null && widget.analysis!.isNotEmpty) ...[
            const SizedBox(height: 8),
            _buildAnalysis(),
          ],
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFE0EDFF), Color(0xFFCFE4FF)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            '第${widget.order}题',
            style: const TextStyle(fontSize: 14, color: Color(0xFF1E3A8A)),
          ),
        ),
        Row(
          children: [
            if (widget.typeLabel.isNotEmpty)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFE6F0FF),
                  border: Border.all(color: const Color(0xFFC7DBFF)),
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Text(
                  widget.typeLabel,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF2563EB),
                  ),
                ),
              ),
            if (widget.scoreLabel.isNotEmpty) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFF4F4F5),
                  border: Border.all(color: const Color(0xFFE5E7EB)),
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Text(
                  widget.scoreLabel,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF6B7280),
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _buildQuestion() {
    return Text(
      widget.question,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: Color(0xFF111827),
        height: 1.5,
      ),
    );
  }

  Widget _buildOptions() {
    return Column(
      children: widget.options.map((option) {
        final state = _getOptionState(option.key);
        return Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: _buildOptionItem(option, state),
        );
      }).toList(),
    );
  }

  Widget _buildOptionItem(QuestionOptionDisplay option, OptionState state) {
    Color backgroundColor;
    Color borderColor;
    Color textColor;
    Color keyColor;
    String? hint;
    Color? hintColor;

    switch (state) {
      case OptionState.correct:
        backgroundColor = const Color(0xFFECFDF3);
        borderColor = const Color(0xFFBBF7D0);
        textColor = const Color(0xFF166534);
        keyColor = const Color(0xFF16A34A);
        hint = '√';
        hintColor = const Color(0xFF10B981);
        break;
      case OptionState.wrong:
        backgroundColor = const Color(0xFFFEF2F2);
        borderColor = const Color(0xFFFECDD3);
        textColor = const Color(0xFFB91C1C);
        keyColor = const Color(0xFFEF4444);
        hint = '×';
        hintColor = const Color(0xFFEF4444);
        break;
      case OptionState.missed:
        backgroundColor = const Color(0xFFEEF2FF);
        borderColor = const Color(0xFFC7D2FE);
        textColor = const Color(0xFF4338CA);
        keyColor = const Color(0xFF2563EB);
        hint = '√';
        hintColor = const Color(0xFF10B981);
        break;
      default:
        backgroundColor = const Color(0xFFF8FAFC);
        borderColor = Colors.transparent;
        textColor = const Color(0xFF1F2937);
        keyColor = const Color(0xFF2563EB);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 8),
      decoration: BoxDecoration(
        color: backgroundColor,
        border: Border.all(color: borderColor),
        borderRadius: BorderRadius.circular(7),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 20,
            child: Text(
              '${option.key}.',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: keyColor,
              ),
            ),
          ),
          const SizedBox(width: 5),
          Expanded(
            child: Text(
              option.text,
              style: TextStyle(fontSize: 14, color: textColor, height: 1.5),
            ),
          ),
          if (hint != null) ...[
            const SizedBox(width: 4),
            Text(
              hint,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: hintColor,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildAnswers() {
    return Column(
      children: [
        Row(
          children: [
            const Text(
              '您的答案：',
              style: TextStyle(fontSize: 14, color: Color(0xFF6B7280)),
            ),
            const SizedBox(width: 4),
            Text(
              _displayUserAnswer,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFFEF4444),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            const Text(
              '正确答案：',
              style: TextStyle(fontSize: 14, color: Color(0xFF6B7280)),
            ),
            const SizedBox(width: 4),
            Text(
              _displayCorrectAnswer,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFF16A34A),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAnalysis() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        borderRadius: BorderRadius.circular(7),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '题目解析：',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            widget.analysis!,
            style: const TextStyle(
              fontSize: 14,
              color: Color(0xFF4B5563),
              height: 1.6,
            ),
            maxLines: _isAnalysisExpanded ? null : 3,
            overflow: _isAnalysisExpanded ? null : TextOverflow.ellipsis,
          ),
          if (widget.analysis!.length > 100)
            GestureDetector(
              onTap: () {
                setState(() {
                  _isAnalysisExpanded = !_isAnalysisExpanded;
                });
              },
              child: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  _isAnalysisExpanded ? '收起' : '展开阅读全文',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF2979FF),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
