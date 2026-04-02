import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:y_flutter/app/widgets/y_charts/y_charts.dart';
import 'package:y_flutter/app/core/styles/y_design_tokens.dart';
import 'shared_showcase.dart';

class YChartsShowcase extends StatelessWidget {
  const YChartsShowcase({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ShowcaseSection(
          title: '折线图 (YLineChart)',
          demo: const YLineChart(
            title: '月度销售环比趋势',
            spots: [
              FlSpot(0, 1.2),
              FlSpot(1, 2.5),
              FlSpot(2, 2.0),
              FlSpot(3, 3.8),
              FlSpot(4, 3.2),
              FlSpot(5, 4.5),
            ],
          ),
          codeSnippet: '''
// 折线图：基于 FlChart 封装
YLineChart(
  spots: const [
    FlSpot(0, 3),
    FlSpot(2, 2),
    FlSpot(4, 5),
  ],
  title: '访问量趋势',
  lineColor: YDesignTokens.primary,
),

// 柱状图
YBarChart(
  barGroups: [
    BarChartGroupData(x: 0, barRods: [BarChartRodData(toY: 8)]),
    BarChartGroupData(x: 1, barRods: [BarChartRodData(toY: 10)]),
  ],
  title: '月度销售',
),

// 饼图
YPieChart(
  sections: [
    PieChartSectionData(value: 40, color: YDesignTokens.primary, title: '40%'),
    PieChartSectionData(value: 30, color: YDesignTokens.success, title: '30%'),
  ],
  title: '市场份额',
),
''',
          params: const {
            'spots': 'List<FlSpot> — 数据点',
            'title': 'String? — 标题',
            'lineColor': 'Color? — 折线颜色',
            'isCurved': 'bool — 是否平滑曲线',
          },
        ),
        ShowcaseSection(
          title: '柱状图 (YBarChart)',
          demo: YBarChart(
            title: '季度目标达成率',
            barGroups: [
              BarChartGroupData(x: 0, barRods: [BarChartRodData(toY: 6, color: YDesignTokens.primary)]),
              BarChartGroupData(x: 1, barRods: [BarChartRodData(toY: 9, color: YDesignTokens.success)]),
              BarChartGroupData(x: 2, barRods: [BarChartRodData(toY: 12, color: YDesignTokens.warning)]),
              BarChartGroupData(x: 3, barRods: [BarChartRodData(toY: 14, color: YDesignTokens.error)]),
            ],
          ),
          codeSnippet: '''YBarChart(
  barGroups: [
    BarChartGroupData(x: 0, barRods: [BarChartRodData(toY: 6, color: YDesignTokens.primary)]),
    // ...
  ],
)''',
        ),
        ShowcaseSection(
          title: '饼图 (YPieChart)',
          demo: YPieChart(
            title: '营收成本构成',
            sections: [
              PieChartSectionData(value: 40, color: YDesignTokens.primary, title: '40%'),
              PieChartSectionData(value: 30, color: YDesignTokens.success, title: '30%'),
              PieChartSectionData(value: 20, color: YDesignTokens.warning, title: '20%'),
              PieChartSectionData(value: 10, color: YDesignTokens.error, title: '10%'),
            ],
          ),
          codeSnippet: '''YPieChart(
  sections: [
    PieChartSectionData(value: 40, color: YDesignTokens.primary, title: '40%'),
    // ...
  ],
)''',
        ),
      ],
    );
  }
}
