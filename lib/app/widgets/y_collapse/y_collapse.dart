import 'package:flutter/material.dart';
import '../../core/styles/y_design_tokens.dart';
import '../y_icon/y_icon.dart';

class YCollapseItem {
  final String keyName;
  final String title;
  final Widget content;
  final Widget? rightContent;
  final bool disabled;

  const YCollapseItem({
    required this.keyName,
    required this.title,
    required this.content,
    this.rightContent,
    this.disabled = false,
  });
}

class YCollapse extends StatefulWidget {
  final List<YCollapseItem> items;
  final bool accordion;
  final List<String> defaultActiveKeys;
  final ValueChanged<List<String>>? onChange;

  const YCollapse({
    super.key,
    required this.items,
    this.accordion = false,
    this.defaultActiveKeys = const [],
    this.onChange,
  });

  @override
  State<YCollapse> createState() => _YCollapseState();
}

class _YCollapseState extends State<YCollapse> {
  late Set<String> _activeKeys;

  @override
  void initState() {
    super.initState();
    _activeKeys = widget.defaultActiveKeys.toSet();
  }

  void _handleTap(String key) {
    setState(() {
      if (widget.accordion) {
        if (_activeKeys.contains(key)) {
          _activeKeys.clear();
        } else {
          _activeKeys.clear();
          _activeKeys.add(key);
        }
      } else {
        if (_activeKeys.contains(key)) {
          _activeKeys.remove(key);
        } else {
          _activeKeys.add(key);
        }
      }
    });

    if (widget.onChange != null) {
      widget.onChange!(_activeKeys.toList());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: YDesignTokens.divider, width: 0.5),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: widget.items.map((item) {
          final isExpanded = _activeKeys.contains(item.keyName);
          return _YCollapseItemWidget(
            item: item,
            isExpanded: isExpanded,
            onTap: () => _handleTap(item.keyName),
          );
        }).toList(),
      ),
    );
  }
}

class _YCollapseItemWidget extends StatefulWidget {
  final YCollapseItem item;
  final bool isExpanded;
  final VoidCallback onTap;

  const _YCollapseItemWidget({
    required this.item,
    required this.isExpanded,
    required this.onTap,
  });

  @override
  State<_YCollapseItemWidget> createState() => _YCollapseItemWidgetState();
}

class _YCollapseItemWidgetState extends State<_YCollapseItemWidget> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _heightFactor;
  late Animation<double> _iconTurns;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(duration: const Duration(milliseconds: 200), vsync: this);
    _heightFactor = _controller.drive(CurveTween(curve: Curves.easeIn));
    _iconTurns = _controller.drive(Tween<double>(begin: 0.0, end: 0.5));
    if (widget.isExpanded) {
      _controller.value = 1.0;
    }
  }

  @override
  void didUpdateWidget(_YCollapseItemWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isExpanded != oldWidget.isExpanded) {
      if (widget.isExpanded) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(color: YDesignTokens.divider, width: 0.5),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            onTap: widget.item.disabled ? null : widget.onTap,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              color: Colors.transparent,
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.item.title,
                      style: TextStyle(
                        fontSize: 14,
                        color: widget.item.disabled ? YDesignTokens.textDisabled : YDesignTokens.textBody,
                        fontWeight: widget.isExpanded ? FontWeight.w600 : FontWeight.w400,
                      ),
                    ),
                  ),
                  if (widget.item.rightContent != null) ...[
                    widget.item.rightContent!,
                    const SizedBox(width: 8),
                  ],
                  RotationTransition(
                    turns: _iconTurns,
                    child: Icon(
                      Icons.keyboard_arrow_down,
                      size: 20,
                      color: widget.item.disabled ? YDesignTokens.textDisabled : YDesignTokens.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizeTransition(
            sizeFactor: _heightFactor,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              color: Colors.white,
              child: widget.item.content,
            ),
          ),
        ],
      ),
    );
  }
}
