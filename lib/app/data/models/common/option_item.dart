import 'package:freezed_annotation/freezed_annotation.dart';

part 'option_item.freezed.dart';
part 'option_item.g.dart';

/// 通用选项项模型
///
/// 用于下拉选择、单选/多选等场景。
///
/// 示例：
/// ```dart
/// final item = OptionItem(label: '选项A', value: '1');
/// ```
@freezed
class OptionItem with _$OptionItem {
  const factory OptionItem({
    /// 显示文本
    required String label,

    /// 选项值
    required String value,

    /// 是否禁用
    @Default(false) bool disabled,

    /// 子选项（树形结构）
    @Default([]) List<OptionItem> children,
  }) = _OptionItem;

  factory OptionItem.fromJson(Map<String, dynamic> json) => _$OptionItemFromJson(json);
}
