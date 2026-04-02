import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/styles/y_design_tokens.dart';

/// Y-Design 代码块组件
/// 用于在应用中展示格式化的示例代码
class YCodeBlock extends StatelessWidget {
  const YCodeBlock({
    required this.code,
    super.key,
    this.language = 'dart',
    this.title,
    this.showCopy = true,
  });

  final String code;
  final String language;
  final String? title;
  final bool showCopy;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF282C34), // 深色背景，类似 Atom One Dark
        borderRadius: BorderRadius.circular(YDesignTokens.radiusM),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(context),
          _buildCodeArea(context),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    if (!showCopy && title == null) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: const BoxDecoration(
        color: Colors.white10,
        borderRadius: BorderRadius.vertical(top: Radius.circular(YDesignTokens.radiusM)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (title != null)
            Text(
              title!,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            )
          else
            Text(
              language.toUpperCase(),
              style: const TextStyle(
                color: Colors.white30,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          if (showCopy)
            GestureDetector(
              onTap: () {
                Clipboard.setData(ClipboardData(text: code));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('已复制到剪贴板'),
                    duration: Duration(seconds: 1),
                  ),
                );
              },
              child: const Icon(
                Icons.copy_rounded,
                color: Colors.white54,
                size: 16,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCodeArea(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.all(16),
      child: SelectableText(
        code,
        style: const TextStyle(
          color: Color(0xFFABB2BF),
          fontFamily: 'monospace',
          fontSize: 13,
          height: 1.5,
        ),
      ),
    );
  }
}
