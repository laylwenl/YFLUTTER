import 'dart:async';
import 'package:food_app/app/core/constants/app_constants.dart';
import 'package:flutter/material.dart';

/// 通用搜索框组件 - 完全按照 uni 项目 SearchBar 样式
class CommonSearchBar extends StatefulWidget {
  /// 提示文本
  final String hintText;

  /// 搜索回调
  final Function(String) onSearch;

  /// 清除回调
  final VoidCallback? onClear;

  /// 内容变化回调
  final Function(String)? onChange;

  /// 是否启用自动搜索（防抖）
  final bool enableAutoSearch;

  /// 防抖延迟时间（毫秒）
  final int debounceMilliseconds;

  /// 背景色（整个搜索框背景）
  final Color backgroundColor;

  /// 搜索按钮背景色
  final Color actionBackgroundColor;

  /// 搜索按钮文本颜色
  final Color actionTextColor;

  /// 圆角半径
  final double borderRadius;

  /// 高度
  final double height;

  /// 内边距
  final EdgeInsets padding;

  /// 搜索图标颜色
  final Color iconColor;

  /// 文本颜色
  final Color textColor;

  /// 提示文本颜色
  final Color hintTextColor;

  /// 是否显示清除按钮
  final bool showClearButton;

  /// 是否显示搜索按钮
  final bool showSearchButton;

  /// 边框颜色
  final Color? borderColor;

  /// 边框宽度
  final double borderWidth;

  const CommonSearchBar({
    super.key,
    required this.hintText,
    required this.onSearch,
    this.onClear,
    this.onChange,
    this.enableAutoSearch = false,
    this.debounceMilliseconds = 500,
    this.backgroundColor = const Color(0xFF0E1A60),
    this.actionBackgroundColor = const Color(0xFF0E1A60),
    this.actionTextColor = Colors.white,
    this.borderRadius = AppConstants.spacingMedium,
    this.height = 40,
    this.padding = const EdgeInsets.symmetric(horizontal: 0, vertical: 0),
    this.iconColor = Colors.white,
    this.textColor = Colors.white,
    this.hintTextColor = Colors.white,
    this.showClearButton = true,
    this.showSearchButton = true,
    this.borderColor,
    this.borderWidth = 1,
  });

  @override
  State<CommonSearchBar> createState() => _CommonSearchBarState();
}

class _CommonSearchBarState extends State<CommonSearchBar> {
  late TextEditingController _controller;
  late FocusNode _focusNode;
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
    _focusNode = FocusNode();
    _controller.addListener(() {
      setState(() {});
      widget.onChange?.call(_controller.text);

      // 如果启用自动搜索，触发防抖搜索
      if (widget.enableAutoSearch) {
        _debounceTimer?.cancel();
        _debounceTimer = Timer(
          Duration(milliseconds: widget.debounceMilliseconds),
          () => widget.onSearch(_controller.text),
        );
      }
    });
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _handleSearch() {
    widget.onSearch(_controller.text);
    _focusNode.unfocus(); // 收起键盘
  }

  void _handleClear() {
    _controller.clear();
    widget.onClear?.call();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final hasText = _controller.text.isNotEmpty;

    return Container(
      padding: widget.padding,
      child: Container(
        height: widget.height,
        decoration: BoxDecoration(
          color: widget.backgroundColor,
          borderRadius: BorderRadius.circular(widget.borderRadius),
          border: widget.borderColor != null
              ? Border.all(
                  color: widget.borderColor!,
                  width: widget.borderWidth,
                )
              : null,
        ),
        child: Row(
          children: [
            // 搜索图标
            Padding(
              padding: const EdgeInsets.only(left: 16, right: 8),
              child: Icon(Icons.search, color: widget.iconColor, size: 20),
            ),

            // 输入框
            Expanded(
              child: TextField(
                controller: _controller,
                focusNode: _focusNode,
                textAlignVertical: TextAlignVertical.center,
                decoration: InputDecoration(
                  hintText: widget.hintText,
                  hintStyle: TextStyle(
                    color: widget.hintTextColor,
                    fontSize: 14,
                  ),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                  isDense: true,
                ),
                style: TextStyle(color: widget.textColor, fontSize: 14),
                onSubmitted: (_) => _handleSearch(),
              ),
            ),

            // 清除按钮（有内容时显示）
            if (widget.showClearButton && hasText)
              GestureDetector(
                onTap: _handleClear,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Icon(
                    Icons.cancel,
                    color: widget.iconColor.withValues(alpha: 0.6),
                    size: 18,
                  ),
                ),
              ),

            // 搜索按钮（可配置显示/隐藏）
            if (widget.showSearchButton)
              GestureDetector(
                onTap: _handleSearch,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  height: widget.height,
                  decoration: BoxDecoration(
                    color: widget.actionBackgroundColor,
                    borderRadius: BorderRadius.only(
                      topRight: Radius.circular(widget.borderRadius),
                      bottomRight: Radius.circular(widget.borderRadius),
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '搜索',
                    style: TextStyle(
                      color: widget.actionTextColor,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
