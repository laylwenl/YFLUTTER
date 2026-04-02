import 'package:flutter/material.dart';
import 'package:y_flutter/app/core/styles/y_design_tokens.dart';
import 'shared_showcase.dart';

class YAffixShowcase extends StatefulWidget {
  const YAffixShowcase({super.key});

  @override
  State<YAffixShowcase> createState() => _YAffixShowcaseState();
}

class _YAffixShowcaseState extends State<YAffixShowcase> {
  final ScrollController _scrollController = ScrollController();
  bool _isFixed = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      final fixed = _scrollController.hasClients && _scrollController.offset > 60;
      if (fixed != _isFixed) {
        setState(() => _isFixed = fixed);
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ShowcaseSection(
          title: '吸顶固钉（滚动触发）',
          demo: Container(
            height: 220,
            clipBehavior: Clip.hardEdge,
            decoration: BoxDecoration(
              border: Border.all(color: YDesignTokens.border),
              borderRadius: BorderRadius.circular(YDesignTokens.radiusM),
            ),
            child: Stack(
              children: [
                ListView(
                  controller: _scrollController,
                  children: [
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        '↑ 向下滚动查看吸顶效果',
                        style: TextStyle(
                          fontSize: 12,
                          color: YDesignTokens.textSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    // 演示吸顶条
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: _isFixed ? YDesignTokens.primary : YDesignTokens.primaryLight,
                        borderRadius: BorderRadius.circular(YDesignTokens.radiusM),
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
                            _isFixed ? '已吸附在容器顶部 ✓' : '滚动后此栏会吸附',
                            style: TextStyle(
                              color: _isFixed ? Colors.white : YDesignTokens.primary,
                              fontWeight: FontWeight.w500,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    for (var i = 1; i <= 15; i++)
                      ListTile(
                        dense: true,
                        leading: const Icon(Icons.circle, size: 6),
                        title: Text('内容项 $i'),
                      ),
                  ],
                ),
              ],
            ),
          ),
          codeSnippet: '''// 配合 ScrollController 使用
YAffix(
  offsetTop: 0,
  scrollController: _scrollController,
  onChanged: (isFixed) {
    // isFixed 为 true 时已触发吸附
    print(isFixed);
  },
  child: Container( // 需要被固定的内容
    child: YTabBar(...),
  ),
)''',
          params: const {
            'child': 'Widget — 需要固定的子组件（必填）',
            'offsetTop': 'double — 距屏幕顶部多少时触发，默认 0',
            'offsetBottom': 'double? — 距屏幕底部触发阈值（与 offsetTop 二选一）',
            'scrollController': 'ScrollController? — 用于监听滚动位置',
            'onChanged': 'ValueChanged<bool>? — 固定状态改变时回调',
          },
        ),
      ],
    );
  }
}
