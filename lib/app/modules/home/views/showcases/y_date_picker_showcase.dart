import 'package:flutter/material.dart';
import 'package:y_flutter/app/widgets/y_date_picker/y_date_picker.dart';
import 'package:y_flutter/app/widgets/y_toast/y_toast.dart';
import 'shared_showcase.dart';

class YDatePickerShowcase extends StatelessWidget {
  const YDatePickerShowcase({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ShowcaseSection(
          title: '日期选择 (YDatePicker)',
          demo: Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              OutlinedButton(
                onPressed: () => YDatePicker.showDatePicker(
                  context: context,
                  onConfirm: (date) {
                    YToast.show(context, message: '选中日期: ${YDatePicker.formatDate(date)}');
                  },
                ),
                child: const Text('选择日期'),
              ),
              OutlinedButton(
                onPressed: () => YDatePicker.showDateTimePicker(
                  context: context,
                  onConfirm: (date) {
                    YToast.show(context, message: '选中时间: ${YDatePicker.formatDateTimeShort(date)}');
                  },
                ),
                child: const Text('日期时间'),
              ),
              OutlinedButton(
                onPressed: () => YDatePicker.showTimePicker(
                  context: context,
                  onConfirm: (date) {
                    YToast.show(context, message: '选中时间: ${YDatePicker.formatTimeShort(date)}');
                  },
                ),
                child: const Text('纯时间'),
              ),
            ],
          ),
          codeSnippet: '''
// 基础日期选择器
YDatePicker.show(
  context,
  title: '选择生日',
  initialDate: DateTime.now(),
  onConfirm: (date) => print('选择了: \$date'),
);

// 带范围限制的日期选择
YDatePicker.show(
  context,
  title: '选择日期',
  minDate: DateTime(2020),
  maxDate: DateTime(2030),
  onConfirm: (date) => print('选择了: \$date'),
);
''',
          params: const {
            'context': 'BuildContext — 上下文 (必填)',
            'onConfirm': 'Function(DateTime) — 确认后的回调 (必填)',
            'initialDate': 'DateTime? — 初始展示日期',
          },
        ),
      ],
    );
  }
}
