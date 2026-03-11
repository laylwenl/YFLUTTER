import 'package:flutter/material.dart';

/// 通用弹出菜单组件
/// 用于在指定位置显示一个带边框、阴影和箭头的弹出菜单
class CommonPopupMenu {
  /// 显示弹出菜单
  ///
  /// [context] 上下文
  /// [anchorKey] 锚点组件的 GlobalKey，菜单将显示在此组件下方
  /// [items] 菜单项列表
  /// [onItemTap] 菜单项点击回调
  /// [offsetY] 垂直偏移量，默认 8（正数向下，负数向上）
  /// [offsetX] 水平偏移量，默认 0
  /// [width] 菜单宽度，默认 120
  /// [backgroundColor] 背景颜色，默认白色
  /// [borderColor] 边框颜色，默认 #E0E0E0
  /// [borderRadius] 圆角半径，默认 8
  /// [itemPadding] 菜单项内边距
  /// [itemTextStyle] 菜单项文字样式
  /// [showDivider] 是否显示分隔线，默认 true
  /// [dividerColor] 分隔线颜色
  /// [showArrow] 是否显示箭头，默认 true
  /// [arrowSize] 箭头大小，默认 8
  static void show({
    required BuildContext context,
    required GlobalKey anchorKey,
    required List<String> items,
    required Function(int index, String item) onItemTap,
    double offsetY = 8,
    double offsetX = 0,
    double width = 120,
    Color backgroundColor = Colors.white,
    Color borderColor = const Color(0xFFE0E0E0),
    double borderRadius = 8,
    EdgeInsets itemPadding = const EdgeInsets.symmetric(
      horizontal: 16,
      vertical: 12,
    ),
    TextStyle itemTextStyle = const TextStyle(
      fontSize: 14,
      color: Color(0xFF333333),
    ),
    bool showDivider = true,
    Color dividerColor = const Color(0xFFE0E0E0),
    bool showArrow = true,
    double arrowSize = 8,
  }) {
    // 获取锚点位置
    final RenderBox? renderBox =
        anchorKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null) return;

    final position = renderBox.localToGlobal(Offset.zero);
    final size = renderBox.size;

    showDialog(
      context: context,
      barrierColor: Colors.transparent,
      barrierDismissible: true,
      builder: (BuildContext dialogContext) {
        return Stack(
          children: [
            // 透明背景，点击关闭
            Positioned.fill(
              child: GestureDetector(
                onTap: () => Navigator.of(dialogContext).pop(),
                child: Container(color: Colors.transparent),
              ),
            ),
            // 弹出菜单
            Positioned(
              left: position.dx + size.width - width + offsetX,
              top: position.dy + size.height + offsetY,
              child: Material(
                color: Colors.transparent,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    // 箭头
                    if (showArrow)
                      Padding(
                        padding: EdgeInsets.only(right: 20 - arrowSize / 2),
                        child: CustomPaint(
                          size: Size(arrowSize * 2, arrowSize),
                          painter: _ArrowPainter(
                            color: backgroundColor,
                            borderColor: borderColor,
                          ),
                        ),
                      ),
                    // 菜单内容
                    Container(
                      width: width,
                      decoration: BoxDecoration(
                        color: backgroundColor,
                        borderRadius: BorderRadius.circular(borderRadius),
                        border: Border.all(color: borderColor, width: 1),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(borderRadius),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: List.generate(items.length, (index) {
                            return _buildMenuItem(
                              context: dialogContext,
                              text: items[index],
                              onTap: () {
                                Navigator.of(dialogContext).pop();
                                onItemTap(index, items[index]);
                              },
                              padding: itemPadding,
                              textStyle: itemTextStyle,
                              showDivider:
                                  showDivider && index < items.length - 1,
                              dividerColor: dividerColor,
                            );
                          }),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  static Widget _buildMenuItem({
    required BuildContext context,
    required String text,
    required VoidCallback onTap,
    required EdgeInsets padding,
    required TextStyle textStyle,
    required bool showDivider,
    required Color dividerColor,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: padding,
        decoration: BoxDecoration(
          border: showDivider
              ? Border(bottom: BorderSide(color: dividerColor, width: 0.5))
              : null,
        ),
        child: Text(text, style: textStyle),
      ),
    );
  }
}

/// 箭头绘制器
class _ArrowPainter extends CustomPainter {
  final Color color;
  final Color borderColor;

  _ArrowPainter({required this.color, required this.borderColor});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final borderPaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    final path = Path()
      ..moveTo(size.width / 2, 0) // 顶点
      ..lineTo(0, size.height) // 左下角
      ..lineTo(size.width, size.height) // 右下角
      ..close();

    // 绘制填充
    canvas.drawPath(path, paint);

    // 绘制边框（只绘制两条斜边）
    final borderPath = Path()
      ..moveTo(0, size.height)
      ..lineTo(size.width / 2, 0)
      ..lineTo(size.width, size.height);

    canvas.drawPath(borderPath, borderPaint);
  }

  @override
  bool shouldRepaint(_ArrowPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.borderColor != borderColor;
  }
}
