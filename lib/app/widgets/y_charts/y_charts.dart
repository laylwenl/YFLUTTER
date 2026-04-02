import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:y_flutter/app/core/styles/y_design_tokens.dart';

/// YCharts - 为 YFlutter 定制的图表库包装器
/// 基于 fl_chart 实现，自动适配主题色和间距
class YLineChart extends StatelessWidget {
  final List<FlSpot> spots;
  final String? title;
  final Color? lineColor;
  final bool showDots;
  final bool isCurved;
  final double? minY;
  final double? maxY;

  const YLineChart({
    super.key,
    required this.spots,
    this.title,
    this.lineColor,
    this.showDots = true,
    this.isCurved = true,
    this.minY,
    this.maxY,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null) ...[
          Text(
            title!,
            style: const TextStyle(
              fontSize: YDesignTokens.fontL,
              fontWeight: FontWeight.bold,
              color: YDesignTokens.primary,
            ),
          ),
          const SizedBox(height: YDesignTokens.spacingM),
        ],
        AspectRatio(
          aspectRatio: 1.7,
          child: LineChart(
            LineChartData(
              gridData: const FlGridData(show: false),
              titlesData: const FlTitlesData(show: false),
              borderData: FlBorderData(show: false),
              minY: minY,
              maxY: maxY,
              lineBarsData: [
                LineChartBarData(
                  spots: spots,
                  isCurved: isCurved,
                  color: lineColor ?? YDesignTokens.primary,
                  barWidth: 4,
                  isStrokeCapRound: true,
                  dotData: FlDotData(show: showDots),
                  belowBarData: BarAreaData(
                    show: true,
                    color: (lineColor ?? YDesignTokens.primary).withValues(alpha: 0.1),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class YBarChart extends StatelessWidget {
  final List<BarChartGroupData> barGroups;
  final String? title;

  const YBarChart({
    super.key,
    required this.barGroups,
    this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null) ...[
          Text(
            title!,
            style: const TextStyle(
              fontSize: YDesignTokens.fontL,
              fontWeight: FontWeight.bold,
              color: YDesignTokens.primary,
            ),
          ),
          const SizedBox(height: YDesignTokens.spacingM),
        ],
        AspectRatio(
          aspectRatio: 1.7,
          child: BarChart(
            BarChartData(
              barGroups: barGroups,
              borderData: FlBorderData(show: false),
              titlesData: const FlTitlesData(show: false),
              gridData: const FlGridData(show: false),
            ),
          ),
        ),
      ],
    );
  }
}

class YPieChart extends StatelessWidget {
  final List<PieChartSectionData> sections;
  final String? title;

  const YPieChart({
    super.key,
    required this.sections,
    this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null) ...[
          Text(
            title!,
            style: const TextStyle(
              fontSize: YDesignTokens.fontL,
              fontWeight: FontWeight.bold,
              color: YDesignTokens.primary,
            ),
          ),
          const SizedBox(height: YDesignTokens.spacingM),
        ],
        AspectRatio(
          aspectRatio: 1.3,
          child: PieChart(
            PieChartData(
              sections: sections,
              sectionsSpace: 2,
              centerSpaceRadius: 40,
            ),
          ),
        ),
      ],
    );
  }
}
