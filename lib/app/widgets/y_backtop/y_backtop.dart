import 'package:flutter/material.dart';
import '../../core/styles/y_design_tokens.dart';

/// Y-Design 回到顶部组件
/// 参考 TDesign 规范，当页面滚动距离超过阈值时浮现，点击后平滑滚回顶部。
class YBacktop extends StatefulWidget {
  const YBacktop({
    super.key,
    required this.controller,
    this.visibilityHeight = 400.0,
    this.bottom = 40.0,
    this.right = 24.0,
    this.icon = Icons.arrow_upward_rounded,
  });

  /// 绑定的滚动控制器
  final ScrollController controller;

  /// 距顶部超过此值时按钮才显示，默认 400
  final double visibilityHeight;

  /// 距底部的距离
  final double bottom;

  /// 距右侧的距离
  final double right;

  /// 自定义图标
  final IconData icon;

  @override
  State<YBacktop> createState() => _YBactopState();
}

class _YBactopState extends State<YBacktop> with SingleTickerProviderStateMixin {
  bool _visible = false;
  late AnimationController _animController;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    widget.controller.addListener(_onScroll);
  }

  void _onScroll() {
    final shouldShow = widget.controller.hasClients &&
        widget.controller.offset >= widget.visibilityHeight;
    if (shouldShow != _visible) {
      setState(() => _visible = shouldShow);
      if (shouldShow) {
        _animController.forward();
      } else {
        _animController.reverse();
      }
    }
  }

  void _scrollToTop() {
    widget.controller.animateTo(
      0,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOut,
    );
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onScroll);
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: widget.bottom,
      right: widget.right,
      child: FadeTransition(
        opacity: _fadeAnim,
        child: _visible
            ? GestureDetector(
                onTap: _scrollToTop,
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: YDesignTokens.primary,
                    borderRadius: BorderRadius.circular(YDesignTokens.radiusCircle),
                    boxShadow: YDesignTokens.shadowMedium,
                  ),
                  child: Icon(widget.icon, color: Colors.white, size: 20),
                ),
              )
            : const SizedBox.shrink(),
      ),
    );
  }
}
