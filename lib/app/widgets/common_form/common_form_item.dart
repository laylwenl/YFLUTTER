import 'package:food_app/app/core/constants/app_constants.dart';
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
class CommonFormItem extends StatefulWidget {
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

  /// 校验规则提示列表（红色小字）
  final List<String>? rules;

  /// 提示文案
  final String? hint;

  /// 当前值
  final dynamic value;

  /// 输入变化回调
  final ValueChanged<String>? onChanged;

  /// 清空回调（用于 textSelect 类型清空按钮）
  final VoidCallback? onClear;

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

  /// 后置插槽（自定义右侧widget）
  final Widget? suffixWidget;

  /// 后置图标列表（多个图标）
  final List<Widget>? suffixIcons;

  /// 是否隐藏文本（密码输入）
  final bool obscureText;

  /// 是否显示清空按钮（默认显示）
  final bool showClearButton;

  const CommonFormItem({
    super.key,
    required this.type,
    required this.title,
    this.subTitle,
    this.tipLabel,
    this.isRequire = false,
    this.isEdit = true,
    this.error = "",
    this.rules,
    this.hint,
    this.value,
    this.onChanged,
    this.onClear,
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
    // Suffix Widget
    this.suffixWidget,
    this.suffixIcons,
    // Obscure Text
    this.obscureText = false,
    // Clear Button
    this.showClearButton = true,
  });

  @override
  State<CommonFormItem> createState() => _CommonFormItemState();
}

class _CommonFormItemState extends State<CommonFormItem> {
  @override
  void initState() {
    super.initState();
    // 监听 controller 变化以更新清空按钮显示状态
    widget.controller?.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    widget.controller?.removeListener(_onTextChanged);
    super.dispose();
  }

  void _onTextChanged() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    Widget formItem;
    switch (widget.type) {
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
    if (!widget.isEdit) {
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
        // 校验规则提示（红色小字）
        if (widget.rules != null && widget.rules!.isNotEmpty)
          Container(
            padding: const EdgeInsets.only(
              left: AppConstants.spacingMedium,
              right: AppConstants.spacingMedium,
              top: 8,
              bottom: 8,
            ),
            color: widget.backgroundColor ?? Colors.transparent,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: widget.rules!
                  .map(
                    (rule) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            '• ',
                            style: TextStyle(
                              fontSize: AppConstants.fontSizeSmall,
                              color: Color(0xFFFA3F3F),
                              height: 1.5,
                            ),
                          ),
                          Expanded(
                            child: Text(
                              rule,
                              style: const TextStyle(
                                fontSize: AppConstants.fontSizeSmall,
                                color: Color(0xFFFA3F3F),
                                height: 1.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
        Divider(
          height: 1,
          thickness: 1,
          color: !widget.isEdit
              ? const Color(0xFFE0E0E0)
              : const Color(0xFFF1F6FF),
        ),
      ],
    );
  }

  /// 文本输入 - BrnTextInputFormItem
  Widget _buildTextInput() {
    // 判断是否有内容
    final hasText = widget.controller?.text.isNotEmpty ?? false;

    // 如果有后缀文本、自定义键盘类型、后置插槽、后置图标或需要清空按钮，使用自定义实现
    if (widget.suffixText != null ||
        widget.keyboardType != null ||
        widget.suffixWidget != null ||
        widget.suffixIcons != null ||
        widget.showClearButton) {
      return Container(
        color: widget.backgroundColor ?? Colors.transparent,
        padding: const EdgeInsets.only(
          top: AppConstants.spacingMedium,
          right: AppConstants.spacingMedium,
          bottom: AppConstants.spacingMedium,
          left: AppConstants.spacingSmall,
        ),
        child: Row(
          children: [
            // 标题部分
            SizedBox(
              width: 120,
              child: Row(
                children: [
                  // 星号占位区域（固定宽度）
                  SizedBox(
                    width: 12,
                    child: widget.isRequire
                        ? const Text(
                            '*',
                            style: TextStyle(
                              color: Color(0xFFFA3F3F),
                              fontSize: AppConstants.fontSizeNormal,
                            ),
                          )
                        : null,
                  ),
                  Expanded(
                    child: Text(
                      widget.title,
                      style: const TextStyle(
                        fontSize: AppConstants.fontSizeNormal,
                        color: Color(0xFF222222),
                      ),
                    ),
                  ),
                  if (widget.tipLabel != null)
                    GestureDetector(
                      onTap: widget.onTip,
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
                      controller: widget.controller,
                      enabled: widget.isEdit,
                      keyboardType: widget.keyboardType,
                      obscureText: widget.obscureText,
                      textAlign: TextAlign.right, // 所有输入框都右对齐
                      style: TextStyle(
                        fontSize: AppConstants.fontSizeNormal,
                        color: widget.isEdit
                            ? const Color(0xFF222222)
                            : const Color(0xFF999999),
                      ),
                      decoration: InputDecoration(
                        hintText: widget.hint,
                        hintStyle: const TextStyle(
                          fontSize: AppConstants.fontSizeNormal,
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
                      onChanged: widget.onChanged,
                    ),
                  ),
                  // 清空按钮（有内容且可编辑时显示）
                  if (widget.showClearButton && hasText && widget.isEdit) ...[
                    const SizedBox(width: 4),
                    GestureDetector(
                      onTap: () {
                        widget.controller?.clear();
                        widget.onChanged?.call('');
                      },
                      child: const Icon(
                        Icons.cancel,
                        size: 18,
                        color: Color(0xFF999999),
                      ),
                    ),
                  ],
                  if (widget.suffixText != null) ...[
                    const SizedBox(width: 4),
                    Text(
                      widget.suffixText!,
                      style: const TextStyle(
                        fontSize: AppConstants.fontSizeNormal,
                        color: Color(0xFF666666),
                      ),
                    ),
                  ],
                  if (widget.suffixIcons != null) ...[
                    const SizedBox(width: 4),
                    ...widget.suffixIcons!,
                  ],
                  if (widget.suffixWidget != null) ...[
                    const SizedBox(width: 4),
                    widget.suffixWidget!,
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
      title: widget.title,
      subTitle: widget.subTitle,
      tipLabel: widget.tipLabel,
      isRequire: widget.isRequire,
      isEdit: widget.isEdit,
      error: widget.error,
      hint: widget.hint,
      controller: widget.controller,
      onChanged: widget.onChanged,
      onTip: widget.onTip,
      backgroundColor: widget.backgroundColor ?? Colors.transparent,
    );
  }

  /// 多行文本输入 - BrnTextBlockInputFormItem
  Widget _buildTextBlockInput() {
    // 判断是否有内容
    final hasText = widget.controller?.text.isNotEmpty ?? false;

    // 使用自定义实现以支持清空按钮
    return Container(
      color: widget.backgroundColor ?? Colors.transparent,
      padding: const EdgeInsets.only(
        top: AppConstants.spacingMedium,
        right: AppConstants.spacingMedium,
        bottom: AppConstants.spacingMedium,
        left: AppConstants.spacingSmall,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 标题行
          Row(
            children: [
              // 星号占位区域（固定宽度）
              SizedBox(
                width: 8,
                child: widget.isRequire
                    ? const Text(
                        '*',
                        style: TextStyle(
                          color: Color(0xFFFA3F3F),
                          fontSize: AppConstants.fontSizeNormal,
                        ),
                      )
                    : null,
              ),
              Text(
                widget.title,
                style: const TextStyle(
                  fontSize: AppConstants.fontSizeNormal,
                  color: Color(0xFF222222),
                ),
              ),
              if (widget.tipLabel != null)
                GestureDetector(
                  onTap: widget.onTip,
                  child: const Padding(
                    padding: EdgeInsets.only(left: 4),
                    child: Icon(
                      Icons.help_outline,
                      size: 16,
                      color: Color(0xFF999999),
                    ),
                  ),
                ),
              const Spacer(),
              // 清空按钮（有内容且可编辑时显示）
              if (widget.showClearButton && hasText && widget.isEdit)
                GestureDetector(
                  onTap: () {
                    widget.controller?.clear();
                    widget.onChanged?.call('');
                  },
                  child: const Icon(
                    Icons.cancel,
                    size: 18,
                    color: Color(0xFF999999),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          // 多行输入框
          TextField(
            controller: widget.controller,
            enabled: widget.isEdit,
            maxLines: 5,
            minLines: 3,
            maxLength: widget.maxCharCount,
            style: TextStyle(
              fontSize: AppConstants.fontSizeNormal,
              color: widget.isEdit
                  ? const Color(0xFF222222)
                  : const Color(0xFF999999),
            ),
            decoration: InputDecoration(
              hintText: widget.hint,
              hintStyle: const TextStyle(
                fontSize: AppConstants.fontSizeNormal,
                color: Color(0xFFCCCCCC),
              ),
              border: OutlineInputBorder(
                borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
                borderRadius: BorderRadius.circular(4),
              ),
              enabledBorder: OutlineInputBorder(
                borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
                borderRadius: BorderRadius.circular(4),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: const BorderSide(color: Color(0xFF0E1A60)),
                borderRadius: BorderRadius.circular(4),
              ),
              disabledBorder: OutlineInputBorder(
                borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
                borderRadius: BorderRadius.circular(4),
              ),
              contentPadding: const EdgeInsets.all(12),
              counterText: widget.maxCharCount != null ? null : '',
            ),
            onChanged: widget.onChanged,
          ),
        ],
      ),
    );
  }

  /// 文本选择 - BrnTextSelectFormItem
  Widget _buildTextSelect() {
    // 判断是否有内容
    final hasValue = widget.value != null && widget.value.toString().isNotEmpty;

    // 选择框的清空按钮只在提供了 onClear 回调时才显示
    // 因为选择框无法自动清空外部状态，必须由外部通过 onClear 处理
    final canShowClear = widget.onClear != null;

    // 使用统一的自定义实现以保持所有字段对齐
    return Container(
      color: widget.backgroundColor ?? Colors.transparent,
      padding: const EdgeInsets.only(
        top: AppConstants.spacingMedium,
        right: AppConstants.spacingMedium,
        bottom: AppConstants.spacingMedium,
        left: AppConstants.spacingSmall,
      ),
      child: Row(
        children: [
          // 标题部分
          SizedBox(
            width: 120,
            child: Row(
              children: [
                // 星号占位区域（固定宽度）
                SizedBox(
                  width: 8,
                  child: widget.isRequire
                      ? const Text(
                          '*',
                          style: TextStyle(
                            color: Color(0xFFFA3F3F),
                            fontSize: AppConstants.fontSizeNormal,
                          ),
                        )
                      : null,
                ),
                Expanded(
                  child: Text(
                    widget.title,
                    style: const TextStyle(
                      fontSize: AppConstants.fontSizeNormal,
                      color: Color(0xFF222222),
                    ),
                  ),
                ),
                if (widget.tipLabel != null)
                  GestureDetector(
                    onTap: widget.onTip,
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
          const SizedBox(width: AppConstants.spacingXSmall),
          // 选择区域
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: widget.isEdit ? widget.onTap : null,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Expanded(
                    child: Text(
                      widget.value?.toString() ?? widget.hint ?? '',
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: AppConstants.fontSizeNormal,
                        color: widget.value != null
                            ? (widget.isEdit
                                  ? const Color(0xFF222222)
                                  : const Color(0xFF999999))
                            : const Color(0xFFCCCCCC),
                      ),
                    ),
                  ),
                  // 清空按钮（有内容、可编辑、提供了 onClear 回调时显示）
                  if (widget.showClearButton &&
                      hasValue &&
                      widget.isEdit &&
                      canShowClear) ...[
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: widget.onClear,
                      child: const Icon(
                        Icons.cancel,
                        size: 18,
                        color: Color(0xFF999999),
                      ),
                    ),
                  ],
                  if (widget.isEdit) ...[
                    const SizedBox(width: 8),
                    const Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                      color: Color(0xFFCCCCCC),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 横向单选 - 自定义实现
  Widget _buildRadioInput() {
    return Container(
      color: widget.backgroundColor ?? Colors.transparent,
      padding: const EdgeInsets.only(
        top: AppConstants.spacingXSmall,
        right: AppConstants.spacingMedium,
        bottom: AppConstants.spacingXSmall,
        left: AppConstants.spacingSmall,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // 标题部分
          SizedBox(
            width: 120,
            child: Row(
              children: [
                // 星号占位区域（固定宽度）
                SizedBox(
                  width: 8,
                  child: widget.isRequire
                      ? const Text(
                          '*',
                          style: TextStyle(
                            color: Color(0xFFFA3F3F),
                            fontSize: AppConstants.fontSizeNormal,
                          ),
                        )
                      : null,
                ),
                Expanded(
                  child: Text(
                    widget.title,
                    style: const TextStyle(
                      fontSize: AppConstants.fontSizeNormal,
                      color: Color(0xFF222222),
                    ),
                  ),
                ),
                if (widget.tipLabel != null)
                  GestureDetector(
                    onTap: widget.onTip,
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
          const SizedBox(width: AppConstants.spacingXSmall),
          // 单选选项部分 - 右对齐
          if (widget.options != null)
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: widget.options!
                    .map(
                      (option) => GestureDetector(
                        onTap: widget.isEdit
                            ? () {
                                widget.onRadioChanged?.call(
                                  widget.value?.toString(),
                                  option,
                                );
                              }
                            : null,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Transform.scale(
                              scale: 0.8,
                              child: Radio<String>(
                                value: option,
                                groupValue: widget.value?.toString(),
                                materialTapTargetSize:
                                    MaterialTapTargetSize.shrinkWrap,
                                onChanged: widget.isEdit
                                    ? (value) {
                                        widget.onRadioChanged?.call(
                                          widget.value?.toString(),
                                          value,
                                        );
                                      }
                                    : null,
                                activeColor: const Color(0xFF3C6FD1),
                              ),
                            ),
                            Text(
                              option,
                              style: TextStyle(
                                fontSize: AppConstants.fontSizeSmall,
                                color: widget.value?.toString() == option
                                    ? const Color(0xFF3C6FD1)
                                    : (widget.isEdit
                                          ? const Color(0xFF222222)
                                          : const Color(0xFF999999)),
                              ),
                            ),
                            const SizedBox(width: 8),
                          ],
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
        ],
      ),
    );
  }

  /// 开关 - BrnSwitchFormItem
  Widget _buildSwitchItem() {
    return BrnSwitchFormItem(
      title: widget.title,
      subTitle: widget.subTitle,
      tipLabel: widget.tipLabel,
      isRequire: widget.isRequire,
      isEdit: widget.isEdit,
      error: widget.error,
      value: widget.switchValue ?? false,
      onChanged: widget.onSwitchChanged,
      onTip: widget.onTip,
      backgroundColor: widget.backgroundColor ?? Colors.transparent,
    );
  }

  /// 多选 - BrnMultiChoiceInputFormItem
  Widget _buildMultiChoiceInput() {
    return BrnMultiChoiceInputFormItem(
      title: widget.title,
      subTitle: widget.subTitle,
      tipLabel: widget.tipLabel,
      isRequire: widget.isRequire,
      isEdit: widget.isEdit,
      error: widget.error,
      value: widget.value as List<String>? ?? [],
      options: widget.multiOptions ?? [],
      onChanged: widget.onMultiChoiceChanged,
      onTip: widget.onTip,
      backgroundColor: widget.backgroundColor ?? Colors.transparent,
    );
  }

  /// 纵向单选 - BrnRadioPortraitInputFormItem
  Widget _buildRadioPortraitInput() {
    return BrnRadioPortraitInputFormItem(
      title: widget.title,
      subTitle: widget.subTitle,
      tipLabel: widget.tipLabel,
      isRequire: widget.isRequire,
      isEdit: widget.isEdit,
      error: widget.error,
      value: widget.value?.toString(),
      options: widget.portraitOptions ?? widget.options,
      onChanged: widget.onRadioChanged,
      onTip: widget.onTip,
      prefixIconType: widget.prefixIconType ?? BrnPrefixIconType.normal,
      onAddTap: widget.onAddTap,
      onRemoveTap: widget.onRemoveTap,
      backgroundColor: widget.backgroundColor ?? Colors.transparent,
    );
  }

  /// 纵向多选 - BrnMultiChoicePortraitInputFormItem
  Widget _buildMultiChoicePortraitInput() {
    return BrnMultiChoicePortraitInputFormItem(
      title: widget.title,
      subTitle: widget.subTitle,
      tipLabel: widget.tipLabel,
      isRequire: widget.isRequire,
      isEdit: widget.isEdit,
      error: widget.error,
      value: widget.value as List<String>? ?? [],
      options: widget.portraitOptions ?? widget.multiOptions ?? [],
      onChanged: widget.onMultiChoiceChanged,
      onTip: widget.onTip,
      prefixIconType: widget.prefixIconType ?? BrnPrefixIconType.normal,
      onAddTap: widget.onAddTap,
      onRemoveTap: widget.onRemoveTap,
      backgroundColor: widget.backgroundColor ?? Colors.transparent,
    );
  }

  /// 标题 - BrnTitleFormItem
  Widget _buildTitleItem() {
    return BrnTitleFormItem(
      title: widget.title,
      subTitle: widget.subTitle,
      tipLabel: widget.tipLabel,
      isRequire: widget.isRequire,
      error: widget.error,
      onTip: widget.onTip,
      backgroundColor: widget.backgroundColor ?? Colors.transparent,
    );
  }
}
