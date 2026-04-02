import 'package:flutter/material.dart';

import '../../core/styles/y_design_tokens.dart';

/// Y-Design 滑动单元格组件
class YSwipeCell extends StatefulWidget {
  const YSwipeCell({
    required this.child,
    super.key,
    this.leftActions,
    this.rightActions,
  });

  final Widget child;
  final List<YSwipeAction>? leftActions;
  final List<YSwipeAction>? rightActions;

  @override
  State<YSwipeCell> createState() => _YSwipeCellState();
}

class _YSwipeCellState extends State<YSwipeCell> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _animation;
  double _dragExtent = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _animation = Tween<Offset>(
      begin: Offset.zero,
      end: Offset.zero,
    ).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onHorizontalDragUpdate: _handleDragUpdate,
      onHorizontalDragEnd: _handleDragEnd,
      child: Stack(
        children: [
          if (_dragExtent < 0 && widget.rightActions != null)
            Positioned(
              right: 0,
              top: 0,
              bottom: 0,
              child: Row(
                children: widget.rightActions!.map((action) => _buildAction(action)).toList(),
              ),
            ),
          if (_dragExtent > 0 && widget.leftActions != null)
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              child: Row(
                children: widget.leftActions!.map((action) => _buildAction(action)).toList(),
              ),
            ),
          SlideTransition(
            position: _animation,
            child: widget.child,
          ),
        ],
      ),
    );
  }

  Widget _buildAction(YSwipeAction action) {
    return GestureDetector(
      onTap: () {
        action.onTap?.call();
        _close();
      },
      child: Container(
        width: 80,
        color: action.backgroundColor ?? YDesignTokens.error,
        alignment: Alignment.center,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (action.icon != null) Icon(action.icon, color: Colors.white, size: 20),
            if (action.icon != null && action.label != null) const SizedBox(height: 4),
            if (action.label != null)
              Text(
                action.label!,
                style: const TextStyle(color: Colors.white, fontSize: 14),
              ),
          ],
        ),
      ),
    );
  }

  void _handleDragUpdate(DragUpdateDetails details) {
    setState(() {
      _dragExtent += details.primaryDelta ?? 0;
      _dragExtent = _dragExtent.clamp(-160.0, 160.0);
      _animation = Tween<Offset>(
        begin: Offset.zero,
        end: Offset(_dragExtent / context.size!.width, 0),
      ).animate(_controller);
      _controller.value = 1.0;
    });
  }

  void _handleDragEnd(DragEndDetails details) {
    if (_dragExtent.abs() < 40) {
      _close();
    }
  }

  void _close() {
    setState(() {
      _dragExtent = 0;
      _animation = Tween<Offset>(
        begin: Offset.zero,
        end: Offset.zero,
      ).animate(_controller);
      _controller.value = 0;
    });
  }
}

class YSwipeAction {
  const YSwipeAction({
    this.label,
    this.icon,
    this.backgroundColor,
    this.onTap,
  });

  final String? label;
  final IconData? icon;
  final Color? backgroundColor;
  final VoidCallback? onTap;
}
