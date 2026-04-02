import 'package:flutter/material.dart';
import 'package:y_flutter/app/widgets/y_calendar/y_calendar_picker.dart';
import 'package:y_flutter/app/widgets/y_button/y_button.dart';
import 'package:y_flutter/app/widgets/y_toast/y_toast.dart';
import 'shared_showcase.dart';

class YCalendarShowcase extends StatelessWidget {
  const YCalendarShowcase({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ShowcaseSection(
          title: '日历选择 (YCalendarPicker)',
          demo: Column(
            children: [
              YButton(
                text: '单个日期选择',
                type: YButtonType.outline,
                onPressed: () {
                  YCalendarPicker.showSingleCalendar(
                    context: context,
                    onConfirm: (date) {
                      YToast.show(context, message: '已选: ${YCalendarPicker.formatDate(date)}');
                    },
                  );
                },
              ),
              const SizedBox(height: 16),
              YButton(
                text: '日期范围选择',
                onPressed: () {
                  YCalendarPicker.showRangeCalendar(
                    context: context,
                    onConfirm: (start, end) {
                      YToast.show(context, message: '区间: ${YCalendarPicker.formatDate(start!)} 至 ${YCalendarPicker.formatDate(end!)}');
                    },
                  );
                },
              ),
            ],
          ),
          codeSnippet: '''
// 单选
YCalendarPicker.showSingleCalendar(
  context: context,
  onConfirm: (date) { ... },
);

// 范围
YCalendarPicker.showRangeCalendar(
  context: context,
  onConfirm: (start, end) { ... },
);
''',
          params: const {
            'context': 'BuildContext - 上下文',
            'title': 'String - 标题',
            'minDate': 'DateTime? - 最小可选日期',
            'maxDate': 'DateTime? - 最大可选日期',
            'onConfirm': 'Function - 确认回调',
          },
        ),
      ],
    );
  }
}
