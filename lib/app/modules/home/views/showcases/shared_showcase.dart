import 'package:flutter/material.dart';
import 'package:y_flutter/app/core/styles/y_design_tokens.dart';
import 'package:y_flutter/app/widgets/y_text/y_text.dart';
import 'package:y_flutter/app/widgets/y_collapse/y_collapse.dart';
import 'package:y_flutter/app/widgets/y_divider/y_divider.dart';

class ShowcaseSection extends StatelessWidget {
  final String title;
  final Widget demo;
  final String? codeSnippet;
  final Map<String, String>? params;

  const ShowcaseSection({
    super.key,
    required this.title,
    required this.demo,
    this.codeSnippet,
    this.params,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(YDesignTokens.radiusL),
        border: Border.all(color: YDesignTokens.border, width: 0.5),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 标题栏
          Padding(
            padding: const EdgeInsets.all(12),
            child: YText(title, fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const YDivider(),
          // 交互演示区域
          Container(
            padding: const EdgeInsets.all(12),
            color: YDesignTokens.background,
            alignment: Alignment.center,
            child: demo,
          ),
          
          if (codeSnippet != null || params != null)
            const YDivider(),

          // 代码与参数 (手风琴)
          if (codeSnippet != null || params != null)
            YCollapse(
              accordion: true,
              items: [
                if (codeSnippet != null)
                  YCollapseItem(
                    keyName: 'code',
                    title: '查看实现代码',
                    content: _CodeBlock(code: codeSnippet!),
                  ),
                if (params != null)
                  YCollapseItem(
                    keyName: 'api',
                    title: 'API 参考',
                    content: _ApiTable(params: params!),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _CodeBlock extends StatelessWidget {
  final String code;
  const _CodeBlock({required this.code});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF6F8FA),
        borderRadius: BorderRadius.circular(YDesignTokens.radiusM),
        border: Border.all(color: YDesignTokens.border, width: 0.5),
      ),
      child: SelectableText(
        code.trim(),
        style: const TextStyle(
          fontFamily: 'monospace',
          fontSize: 13,
          color: Color(0xFF24292F),
          height: 1.5,
        ),
      ),
    );
  }
}

class _ApiTable extends StatelessWidget {
  final Map<String, String> params;
  const _ApiTable({required this.params});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: params.entries.map((e) {
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: YDesignTokens.border, width: 0.5)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 2,
                child: Text(
                  e.key, 
                  style: const TextStyle(
                    color: YDesignTokens.primary, 
                    fontWeight: FontWeight.w500,
                    fontFamily: 'monospace',
                  ),
                ),
              ),
              Expanded(
                flex: 3,
                child: YText(e.value, type: YTextType.secondary, fontSize: 12),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
