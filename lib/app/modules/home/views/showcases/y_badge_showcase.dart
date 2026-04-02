import 'package:flutter/material.dart';
import 'package:y_flutter/app/widgets/y_tag/y_tag.dart';
import 'package:y_flutter/app/widgets/y_space/y_space.dart';
import 'package:y_flutter/app/core/styles/y_design_tokens.dart';
import 'shared_showcase.dart';

class YBadgeShowcase extends StatelessWidget {
  const YBadgeShowcase({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ShowcaseSection(
          title: '数字徽标 (YBadge)',
          demo: YSpace(
            size: 32,
            children: [
              YBadge(
                count: 8,
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0F0F0),
                    borderRadius: BorderRadius.circular(YDesignTokens.radiusS),
                  ),
                  child: const Icon(Icons.shopping_cart_outlined, size: 24),
                ),
              ),
              YBadge(
                count: 120,
                overflowCount: 99,
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0F0F0),
                    borderRadius: BorderRadius.circular(YDesignTokens.radiusS),
                  ),
                  child: const Icon(Icons.email_outlined, size: 24),
                ),
              ),
            ],
          ),
          codeSnippet: '''YBadge(
  count: 8,
  child: Icon(Icons.shopping_cart),
)''',
          params: const {
            'count': 'int? — 显示的数字',
            'dot': 'bool — 是否仅显示一个小红点，默认 false',
            'overflowCount': 'int — 最大显示数值，超过则显示 "+"，默认 99',
            'child': 'Widget? — 被标记的基础组件',
          },
        ),
        ShowcaseSection(
          title: '小红点模式',
          demo: YSpace(
            size: 32,
            children: [
              YBadge(
                dot: true,
                child: const Icon(Icons.notifications_outlined, size: 28),
              ),
              YBadge(
                dot: true,
                child: const Text('新消息提示', style: TextStyle(fontSize: 16)),
              ),
            ],
          ),
          codeSnippet: '''YBadge(
  dot: true,
  child: Icon(Icons.notifications),
)''',
        ),
      ],
    );
  }
}
