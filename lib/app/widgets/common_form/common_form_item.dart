import 'package:flutter/material.dart';
import 'package:bruno/bruno.dart';

/// 通用表单项类型
enum CommonFormItemType {
  text, // 文本输入 - BrnTextInputFormItem
  textBlock, // 多行文本输入 - BrnTextBlockInputFormItem
  textSelect, // 文本选择 - BrnTextSelectFormItem
  radio, // 横向单选 - BrnRadioInputFormItem
  radioPortrait, // 纵向单选 - BrnRadioPortraitInputFormItem
  switchItem, // 开关 - BrnSwitchFormItem
  multiChoice, // 多选 - BrnMultiChoiceInputFormItem
  multiChoicePortrait, // 纵向多选 - BrnMultiChoicePortraitInputFormItem
  title, // 标题 - BrnTitleFormItem
}

/// 通用表单项组件
///
/// 完全基于 Bruno UI 框架封装，支持常用 Bruno 表单组件
class CommonFormItem extends StatelessWidget {
  /// 表单项类型
  final CommonFormItemType type;

  /// 录入项标题
  final String title;

  /// 录入项子标题
  final String? subTitle;

  /// 录入项提示（问号图标&文案）
  final String? tipLabel;

  /// 录入项是否为必填项
  final bool isRequire;

  /// 录入项是否可编辑
  final bool isEdit;

  /// 录入项错误提示
  final String error;

  /// 提示文案
  final String? hint;

  /// 当前值
  final dynamic value;

  /// 输入变化回调
  final ValueChanged<String>? onChanged;

  /// 点击"？"图标回调
  final VoidCallback? onTip;

  /// 点击回调（用于 textSelect 类型）
  final VoidCallback? onTap;

  /// TextEditingController
  final TextEditingController? controller;

  /// 背景色
  final Color? backgroundColor;

  /// 后缀文本（单位等）
  final String? suffixText;

  /// 键盘类型
  final TextInputType? keyboardType;

  // ========== BrnRadioInputFormItem 专用参数 ==========
  /// 单选选项列表
  final List<String>? options;

  /// 单选值变化回调
  final OnBrnFormRadioValueChanged? onRadioChanged;

  // ========== BrnTextBlockInputFormItem 专用参数 ==========
  /// 最大字符数
  final int? maxCharCount;

  // ========== BrnMultiChoiceInputFormItem 专用参数 ==========
  /// 多选选项列表
  final List<String>? multiOptions;

  /// 多选值变化回调
  final OnBrnFormMultiChoiceValueChanged? onMultiChoiceChanged;

  // ========== BrnSwitchFormItem 专用参数 ==========
  /// 开关值
  final bool? switchValue;

  /// 开关值变化回调
  final OnBrnFormSwitchChanged? onSwitchChanged;

  // ========== BrnRadioPortraitInputFormItem 专用参数 ==========
  /// 纵向单选选项列表
  final List<String>? portraitOptions;

  /// 前缀图标类型（添加/删除/正常）
  final String? prefixIconType;

  /// 点击添加图标回调
  final VoidCallback? onAddTap;

  /// 点击删除图标回调
  final VoidCallback? onRemoveTap;

  const CommonFormItem({
    super.key,
    required this.type,
    required this.title,
    this.subTitle,
    this.tipLabel,
    this.isRequire = false,
    this.isEdit = true,
    this.error = "",
    this.hint,
    this.value,
    this.onChanged,
    this.onTip,
    this.onTap,
    this.controller,
    this.backgroundColor,
    this.suffixText,
    this.keyboardType,
    // Radio
    this.options,
    this.onRadioChanged,
    // TextBlock
    this.maxCharCount,
    // MultiChoice
    this.multiOptions,
    this.onMultiChoiceChanged,
    // Switch
    this.switchValue,
    this.onSwitchChanged,
    // RadioPortrait
    this.portraitOptions,
    // Prefix Icon
    this.prefixIconType,
    this.onAddTap,
    this.onRemoveTap,
  });

  @override
  Widget build(BuildContext context) {
    Widget formItem;
    switch (type) {
      case CommonFormItemType.text:
        formItem = _buildTextInput();
        break;
      case CommonFormItemType.textBlock:
        formItem = _buildTextBlockInput();
        break;
      case CommonFormItemType.textSelect:
        formItem = _buildTextSelect();
        break;
      case CommonFormItemType.radio:
        formItem = _buildRadioInput();
        break;
      case CommonFormItemType.radioPortrait:
        formItem = _buildRadioPortraitInput();
        break;
      case CommonFormItemType.switchItem:
        formItem = _buildSwitchItem();
        break;
      case CommonFormItemType.multiChoice:
        formItem = _buildMultiChoiceInput();
        break;
      case CommonFormItemType.multiChoicePortrait:
        formItem = _buildMultiChoicePortraitInput();
        break;
      case CommonFormItemType.title:
        formItem = _buildTitleItem();
        break;
    }

    // 禁用状态下，覆盖主题以使 TextField 背景透明
    if (!isEdit) {
      formItem = Theme(
        data: Theme.of(context).copyWith(
          inputDecorationTheme: Theme.of(context).inputDecorationTheme.copyWith(
            filled: true,
            fillColor: Colors.transparent,
          ),
        ),
        child: formItem,
      );
    }

    // 为每个表单项添加底部分割线
    // 禁用状态下使用更深的颜色以确保可见
    return Column(
      children: [
        formItem,
        Divider(
          height: 1,
          thickness: 1,
          color: !isEdit ? const Color(0xFFE0E0E0) : const Color(0xFFF1F6FF),
        ),
      ],
    );
  }

  /// 文本输入 - BrnTextInputFormItem
  Widget _buildTextInput() {
    // 如果有后缀文本或自定义键盘类型，使用自定义实现
    if (suffixText != null || keyboardType != null) {
      return Container(
        color: backgroundColor ?? Colors.transparent,
        padding: const EdgeInsets.fromLTRB(20, 15, 20, 15),
        child: Row(
          children: [
            // 标题部分
            SizedBox(
              width: 120,
              child: Row(
                children: [
                  if (isRequire)
                    const Text(
                      '* ',
                      style: TextStyle(color: Color(0xFFFA3F3F), fontSize: 16),
                    ),
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        color: Color(0xFF222222),
                      ),
                    ),
                  ),
                  if (tipLabel != null)
                    GestureDetector(
                      onTap: onTip,
                      child: const Padding(
                        padding: EdgeInsets.only(left: 4),
                        child: Icon(
                          Icons.help_outline,
                          size: 16,
                          color: Color(0xFF999999),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            // 输入框部分
            Expanded(
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: controller,
                      enabled: isEdit,
                      keyboardType: keyboardType,
                      textAlign: TextAlign.right, // 文字居右
                      style: TextStyle(
                        fontSize: 16,
                        color: isEdit
                            ? const Color(0xFF222222)
                            : const Color(0xFF999999),
                      ),
                      decoration: InputDecoration(
                        hintText: hint,
                        hintStyle: const TextStyle(
                          fontSize: 16,
                          color: Color(0xFFCCCCCC),
                        ),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        disabledBorder: InputBorder.none,
                        errorBorder: InputBorder.none,
                        focusedErrorBorder: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                      onChanged: onChanged,
                    ),
                  ),
                  if (suffixText != null) ...[
                    const SizedBox(width: 8),
                    Text(
                      suffixText!,
                      style: const TextStyle(
                        fontSize: 16,
                        color: Color(0xFF666666),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      );
    }

    // 默认使用 BrnTextInputFormItem
    return BrnTextInputFormItem(
      title: title,
      subTitle: subTitle,
      tipLabel: tipLabel,
      isRequire: isRequire,
      isEdit: isEdit,
      error: error,
      hint: hint,
      controller: controller,
      onChanged: onChanged,
      onTip: onTip,
      backgroundColor: backgroundColor ?? Colors.transparent,
    );
  }

  /// 多行文本输入 - BrnTextBlockInputFormItem
  Widget _buildTextBlockInput() {
    return BrnTextBlockInputFormItem(
      title: title,
      subTitle: subTitle,
      tipLabel: tipLabel,
      isRequire: isRequire,
      isEdit: isEdit,
      error: error,
      hint: hint,
      maxCharCount: maxCharCount,
      controller: controller,
      onChanged: onChanged,
      onTip: onTip,
      backgroundColor: backgroundColor ?? Colors.transparent,
    );
  }

  /// 文本选择 - BrnTextSelectFormItem
  Widget _buildTextSelect() {
    return BrnTextSelectFormItem(
      title: title,
      subTitle: subTitle,
      tipLabel: tipLabel,
      isRequire: isRequire,
      isEdit: isEdit,
      error: error,
      hint: hint,
      value: value?.toString(),
      onTap: onTap,
      onTip: onTip,
      backgroundColor: backgroundColor ?? Colors.transparent,
    );
  }

  /// 横向单选 - BrnRadioInputFormItem
  Widget _buildRadioInput() {
    return BrnRadioInputFormItem(
      title: title,
      subTitle: subTitle,
      tipLabel: tipLabel,
      isRequire: isRequire,
      isEdit: isEdit,
      error: error,
      value: value?.toString(),
      options: options,
      onChanged: onRadioChanged,
      onTip: onTip,
      backgroundColor: backgroundColor ?? Colors.transparent,
    );
  }

  /// 开关 - BrnSwitchFormItem
  Widget _buildSwitchItem() {
    return BrnSwitchFormItem(
      title: title,
      subTitle: subTitle,
      tipLabel: tipLabel,
      isRequire: isRequire,
      isEdit: isEdit,
      error: error,
      value: switchValue ?? false,
      onChanged: onSwitchChanged,
      onTip: onTip,
      backgroundColor: backgroundColor ?? Colors.transparent,
    );
  }

  /// 多选 - BrnMultiChoiceInputFormItem
  Widget _buildMultiChoiceInput() {
    return BrnMultiChoiceInputFormItem(
      title: title,
      subTitle: subTitle,
      tipLabel: tipLabel,
      isRequire: isRequire,
      isEdit: isEdit,
      error: error,
      value: value as List<String>? ?? [],
      options: multiOptions ?? [],
      onChanged: onMultiChoiceChanged,
      onTip: onTip,
      backgroundColor: backgroundColor ?? Colors.transparent,
    );
  }

  /// 纵向单选 - BrnRadioPortraitInputFormItem
  Widget _buildRadioPortraitInput() {
    return BrnRadioPortraitInputFormItem(
      title: title,
      subTitle: subTitle,
      tipLabel: tipLabel,
      isRequire: isRequire,
      isEdit: isEdit,
      error: error,
      value: value?.toString(),
      options: portraitOptions ?? options,
      onChanged: onRadioChanged,
      onTip: onTip,
      prefixIconType: prefixIconType ?? BrnPrefixIconType.normal,
      onAddTap: onAddTap,
      onRemoveTap: onRemoveTap,
      backgroundColor: backgroundColor ?? Colors.transparent,
    );
  }

  /// 纵向多选 - BrnMultiChoicePortraitInputFormItem
  Widget _buildMultiChoicePortraitInput() {
    return BrnMultiChoicePortraitInputFormItem(
      title: title,
      subTitle: subTitle,
      tipLabel: tipLabel,
      isRequire: isRequire,
      isEdit: isEdit,
      error: error,
      value: value as List<String>? ?? [],
      options: portraitOptions ?? multiOptions ?? [],
      onChanged: onMultiChoiceChanged,
      onTip: onTip,
      prefixIconType: prefixIconType ?? BrnPrefixIconType.normal,
      onAddTap: onAddTap,
      onRemoveTap: onRemoveTap,
      backgroundColor: backgroundColor ?? Colors.transparent,
    );
  }

  /// 标题 - BrnTitleFormItem
  Widget _buildTitleItem() {
    return BrnTitleFormItem(
      title: title,
      subTitle: subTitle,
      tipLabel: tipLabel,
      isRequire: isRequire,
      error: error,
      onTip: onTip,
      backgroundColor: backgroundColor ?? Colors.transparent,
    );
  }
}
