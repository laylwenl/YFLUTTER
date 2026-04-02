import 'package:flutter/material.dart';
import '../../core/styles/y_design_tokens.dart';

/// Y-Design 固钉组件
/// 参考 Ant Design 规范，将元素固定在页面或容器的特定位置。
/// 配合 [scrollController] 监听滚动，超过 [offsetTop] 后触发吸附。
class YAffix extends StatefulWidget {
  const YAffix({
    super.key,
    required this.child,
    this.offsetTop = 0,
    this.offsetBottom,
    this.scrollController,
    this.onChanged,
  });

  /// 被固定的子组件
  final Widget child;

  /// 距屏幕顶部的偏移量，超过后触发固定
  final double offsetTop;

  /// 距屏幕底部的偏移量（与 offsetTop 二选一）
  final double? offsetBottom;

  /// 外部传入的 ScrollController，用于监听滚动位置
  final ScrollController? scrollController;

  /// 固定状态改变时的回调，参数为是否处于固定状态
  final ValueChanged<bool>? onChanged;

  @override
  State<YAffix> createState() => _YAffixState();
}

class _YAffixState extends State<YAffix> {
  bool _isFixed = false;
  final GlobalKey _childKey = GlobalKey();
  double _originalTop = 0;

  void _onScroll() {
    final renderBox = _childKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null) return;

    final offset = renderBox.localToGlobal(Offset.zero);

    bool shouldFix;
    if (widget.offsetBottom != null) {
      final screenHeight = MediaQuery.of(context).size.height;
      shouldFix = offset.dy + renderBox.size.height >=
          screenHeight - widget.offsetBottom!;
    } else {
      shouldFix = offset.dy <= widget.offsetTop;
    }

    if (shouldFix != _isFixed) {
      setState(() => _isFixed = shouldFix);
      widget.onChanged?.call(shouldFix);
    }
  }

  @override
  void initState() {
    super.initState();
    widget.scrollController?.addListener(_onScroll);
  }

  @override
  void didUpdateWidget(YAffix oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.scrollController != widget.scrollController) {
      oldWidget.scrollController?.removeListener(_onScroll);
      widget.scrollController?.addListener(_onScroll);
    }
  }

  @override
  void dispose() {
    widget.scrollController?.removeListener(_onScroll);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isFixed) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 占位符，保持原始布局空间
          Opacity(
            opacity: 0,
            child: KeyedSubtree(key: _childKey, child: widget.child),
          ),
          // 固定层通过 Overlay 实现
          _buildFixedOverlay(),
        ],
      );
    }

    return KeyedSubtree(key: _childKey, child: widget.child);
  }

  Widget _buildFixedOverlay() {
    return Overlay(
      initialEntries: [
        OverlayEntry(
          builder: (context) => Positioned(
            top: widget.offsetTop,
            left: 0,
            right: 0,
            child: Material(
              elevation: 2,
              color: Colors.transparent,
              child: widget.child,
            ),
          ),
        ),
      ],
    );
  }
}

/// YAffix 更轻量的演示版本
/// 适合在 Showcase 中通过 ScrollController 直观展示吸顶效果
class YAffixDemo extends StatefulWidget {
  const YAffixDemo({super.key, required this.child, required this.scrollController});
  final Widget child;
  final ScrollController scrollController;

  @override
  State<YAffixDemo> createState() => _YAffixDemoState();
}

class _YAffixDemoState extends State<YAffixDemo> {
  bool _isFixed = false;

  @override
  void initState() {
    super.initState();
    widget.scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    final isFixed = widget.scrollController.offset > 60;
    if (isFixed != _isFixed) {
      setState(() => _isFixed = isFixed);
    }
  }

  @override
  void dispose() {
    widget.scrollController.removeListener(_onScroll);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: _isFixed ? YDesignTokens.primary : YDesignTokens.primaryLight,
        boxShadow: _isFixed ? YDesignTokens.shadowMedium : [],
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: YDesignTokens.spacingM,
        vertical: YDesignTokens.spacingS,
      ),
      child: Row(
        children: [
          Icon(
            _isFixed ? Icons.push_pin_rounded : Icons.push_pin_outlined,
            size: 16,
            color: _isFixed ? Colors.white : YDesignTokens.primary,
          ),
          const SizedBox(width: 8),
          Text(
            _isFixed ? '已吸附在顶部 ✓' : '向下滚动查看吸顶效果',
            style: TextStyle(
              color: _isFixed ? Colors.white : YDesignTokens.primary,
              fontSize: YDesignTokens.fontBase,
              fontWeight: FontWeight.w500,
            ),
          ),
          if (_isFixed) ...[
            const Spacer(),
            widget.child,
          ],
        ],
      ),
    );
  }
}
