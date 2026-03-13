import 'package:flutter/material.dart';
import 'package:bruno/bruno.dart';

/// 通用单选选择器
/// 
/// 基于 Bruno 的 BrnMultiDataPicker 实现
class CommonSinglePicker {
  /// 显示单选选择器
  /// 
  /// [context] 上下文
  /// [title] 标题
  /// [options] 选项列表，格式：[{'label': '显示文本', 'value': '值'}]
  /// [selectedValue] 当前选中的值
  /// [onConfirm] 确认回调，返回选中的值
  static void show({
    required BuildContext context,
    required String title,
    required List<Map<String, dynamic>> options,
    dynamic selectedValue,
    required Function(dynamic) onConfirm,
  }) {
    final delegate = _SinglePickerDelegate(
      options: options,
      selectedValue: selectedValue,
    );

    final picker = BrnMultiDataPicker(
      context: context,
      title: title,
      delegate: delegate,
      confirmClick: (selectedIndexList) {
        if (selectedIndexList.isNotEmpty) {
          final index = selectedIndexList[0] as int;
          if (index >= 0 && index < options.length) {
            final selectedOption = options[index];
            onConfirm(selectedOption['value']);
          }
        }
      },
    );

    picker.show();
  }
}

/// 单选选择器数据适配器
class _SinglePickerDelegate extends BrnMultiDataPickerDelegate {
  final List<Map<String, dynamic>> options;
  final dynamic selectedValue;

  _SinglePickerDelegate({
    required this.options,
    this.selectedValue,
  });

  @override
  int numberOfComponent() {
    return 1; // 单列
  }

  @override
  int numberOfRowsInComponent(int component) {
    return options.length;
  }

  @override
  String titleForRowInComponent(int component, int index) {
    if (index >= 0 && index < options.length) {
      return options[index]['label']?.toString() ?? '';
    }
    return '';
  }

  @override
  double? rowHeightForComponent(int component) {
    return 50.0; // 增加行高从44到50
  }

  @override
  void selectRowInComponent(int component, int row) {
    // 单选不需要联动
  }

  @override
  int initSelectedRowForComponent(int component) {
    if (selectedValue == null) return 0;
    
    // 查找当前选中值的索引
    final index = options.indexWhere(
      (opt) => opt['value'].toString() == selectedValue.toString(),
    );
    
    return index >= 0 ? index : 0;
  }
}
