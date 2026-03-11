import 'package:flutter/material.dart';
import '../../../../../core/constants/app_constants.dart';

class QuestionStatsTable extends StatelessWidget {
  final int singleCount;
  final int multiCount;
  final int judgeCount;
  final int essayCount;
  final int totalCount;

  const QuestionStatsTable({
    super.key,
    required this.singleCount,
    required this.multiCount,
    required this.judgeCount,
    required this.essayCount,
    required this.totalCount,
  });

  @override
  Widget build(BuildContext context) {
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
      child: Table(
        border: TableBorder.all(color: const Color(0xFFE5E7EB), width: 1),
        children: [
          // 表头
          TableRow(
            decoration: const BoxDecoration(color: Color(0xFFF9FAFB)),
            children: [
              _buildHeaderCell('单选题'),
              _buildHeaderCell('多选题'),
              _buildHeaderCell('判断题'),
              if (essayCount > 0) _buildHeaderCell('简述题'),
              _buildHeaderCell('总题目'),
            ],
          ),
          // 数据行
          TableRow(
            children: [
              _buildDataCell('$singleCount 道'),
              _buildDataCell('$multiCount 道'),
              _buildDataCell('$judgeCount 道'),
              if (essayCount > 0) _buildDataCell('$essayCount 道'),
              _buildDataCell('$totalCount 道'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderCell(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: Color(0xFF4B5563),
        ),
      ),
    );
  }

  Widget _buildDataCell(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 14, color: Color(0xFF1F2937)),
      ),
    );
  }
}
