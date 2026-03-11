import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';

/// 带后缀图标的通用表单项组件
/// 
/// 与 CommonFormItem 样式保持一致，但支持在输入框右侧添加自定义图标
class CommonFormItemWithSuffix extends StatelessWidget {
  /// 录入项标题
  final String title;
  
  /// 录入项是否为必填项
  final bool isRequire;
  
  /// 录入项错误提示
  final String error;
  
  /// 提示文案
  final String? hint;
  
  /// TextEditingController
  final TextEditingController? controller;
  
  /// 输入变化回调
  final ValueChanged<String>? onChanged;
  
  /// 后缀图标
  final Widget? suffixIcon;
  
  /// 后缀图标点击回调
  final VoidCallback? onSuffixTap;
  
  /// 背景色
  final Color? backgroundColor;

  const CommonFormItemWithSuffix({
    super.key,
    required this.title,
    this.isRequire = false,
    this.error = "",
    this.hint,
    this.controller,
    this.onChanged,
    this.suffixIcon,
    this.onSuffixTap,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          color: backgroundColor ?? Colors.transparent,
          padding: EdgeInsets.symmetric(
            horizontal: AppConstants.spacingLarge,
            vertical: AppConstants.spacingMedium,
          ),
          child: Row(
            children: [
              // 必填标记
              if (isRequire)
                const Text(
                  '*',
                  style: TextStyle(
                    color: Color(0xFFFF4D4F),
                    fontSize: 14,
                  ),
                ),
              if (isRequire) const SizedBox(width: 4),
              
              // 标题
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  color: Color(0xFF262626),
                ),
              ),
              
              const Spacer(),
              
              // 输入框
              Expanded(
                flex: 2,
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: controller,
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF262626),
                        ),
                        decoration: InputDecoration(
                          hintText: hint,
                          hintStyle: const TextStyle(
                            color: Color(0xFF999999),
                            fontSize: 14,
                          ),
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                        ),
                        onChanged: onChanged,
                      ),
                    ),
                    
                    // 后缀图标
                    if (suffixIcon != null) ...[
                      const SizedBox(width: AppConstants.spacingSmall),
                      GestureDetector(
                        onTap: onSuffixTap,
                        child: suffixIcon!,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        
        // 错误提示
        if (error.isNotEmpty)
          Container(
            color: backgroundColor ?? Colors.transparent,
            padding: EdgeInsets.only(
              left: AppConstants.spacingLarge,
              right: AppConstants.spacingLarge,
              bottom: AppConstants.spacingSmall,
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 14,
                  color: Color(0xFFFA3F3F),
                ),
                const SizedBox(width: 4),
                Text(
                  error,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFFFA3F3F),
                  ),
                ),
              ],
            ),
          ),
        
        // 分割线
        const Divider(
          height: 1,
          thickness: 1,
          color: Color(0xFFF1F6FF),
        ),
      ],
    );
  }
}
