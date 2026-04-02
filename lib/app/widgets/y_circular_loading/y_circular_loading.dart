import 'package:flutter/material.dart';

/// 自定义加载组件
/// 
/// 基于 Material [CircularProgressIndicator] 的自定义加载动画，支持修改大小、颜色和描述文字。
class YCircularLoading extends StatelessWidget {
  const YCircularLoading({
    super.key,
    this.message,
    this.size = 40.0,
    this.color,
  });

  /// 加载描述文字
  final String? message;
  
  /// 加载指示器的大小标志
  final double size;
  
  /// 加载指示器的颜色，未指定则使用当期主题的 PrimaryColor
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: size,
            height: size,
            child: CircularProgressIndicator(
              strokeWidth: 3.0,
              valueColor: AlwaysStoppedAnimation<Color>(
                color ?? Theme.of(context).primaryColor,
              ),
            ),
          ),
          if (message != null) ...[
            const SizedBox(height: 16),
            Text(
              message!,
              style: TextStyle(
                fontSize: 14,
                color: Theme.of(context).textTheme.bodyMedium?.color ?? Colors.grey[600],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
