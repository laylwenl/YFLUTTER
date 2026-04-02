import 'package:flutter/material.dart';
import 'package:y_flutter/app/core/styles/y_design_tokens.dart';
import 'shared_showcase.dart';

/// YPopup (弹出层) Showcase
/// 演示 showModalBottomSheet 风格的弹出层
class YPopupShowcase extends StatelessWidget {
  const YPopupShowcase({super.key});

  void _showPopup(BuildContext context, {bool isFullScreen = false}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: isFullScreen,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Container(
          padding: const EdgeInsets.all(24),
          height: isFullScreen ? MediaQuery.of(context).size.height * 0.9 : null,
          child: Column(
            mainAxisSize: isFullScreen ? MainAxisSize.max : MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: YDesignTokens.divider,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text('弹出层标题', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),
              const Text(
                '这是弹出层的内容区域，可以放置任意 Widget，如表单、列表、图文等。YPopup 支持标准的底部弹出和全屏弹出两种模式。',
                style: TextStyle(color: YDesignTokens.textSecondary, height: 1.6),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('取消'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(ctx),
                      style: ElevatedButton.styleFrom(backgroundColor: YDesignTokens.primary),
                      child: const Text('确认', style: TextStyle(color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ShowcaseSection(
          title: '底部弹出层',
          demo: Center(
            child: ElevatedButton(
              onPressed: () => _showPopup(context),
              style: ElevatedButton.styleFrom(backgroundColor: YDesignTokens.primary),
              child: const Text('打开弹出层', style: TextStyle(color: Colors.white)),
            ),
          ),
          codeSnippet: '''// YPopup 基于 showModalBottomSheet 封装
showModalBottomSheet(
  context: context,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
  ),
  builder: (ctx) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      // 弹层内容
    ],
  ),
);''',
          params: const {
            'isScrollControlled': 'bool — true 时支持全屏高度',
            'shape': 'ShapeBorder — 自定义圆角形状',
            'builder': 'WidgetBuilder — 弹层内容构建器',
          },
        ),
        ShowcaseSection(
          title: '全屏弹出层（抽屉式）',
          demo: Center(
            child: OutlinedButton.icon(
              onPressed: () => _showPopup(context, isFullScreen: true),
              icon: const Icon(Icons.open_in_full_rounded, size: 18),
              label: const Text('全屏弹出层'),
            ),
          ),
          codeSnippet: '''showModalBottomSheet(
  context: context,
  isScrollControlled: true, // 允许全屏高度
  builder: (ctx) => Container(
    height: MediaQuery.of(context).size.height * 0.9,
    ...
  ),
);''',
        ),
        ShowcaseSection(
          title: '操作菜单（Action Sheet）',
          demo: Center(
            child: OutlinedButton(
              onPressed: () {
                showModalBottomSheet(
                  context: context,
                  builder: (ctx) => SafeArea(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ListTile(
                          leading: const Icon(Icons.camera_alt_outlined),
                          title: const Text('拍照'),
                          onTap: () => Navigator.pop(ctx),
                        ),
                        ListTile(
                          leading: const Icon(Icons.photo_library_outlined),
                          title: const Text('从相册选择'),
                          onTap: () => Navigator.pop(ctx),
                        ),
                        ListTile(
                          leading: const Icon(Icons.file_upload_outlined),
                          title: const Text('选择文件'),
                          onTap: () => Navigator.pop(ctx),
                        ),
                        const Divider(),
                        ListTile(
                          title: const Text('取消', textAlign: TextAlign.center, style: TextStyle(color: YDesignTokens.textSecondary)),
                          onTap: () => Navigator.pop(ctx),
                        ),
                      ],
                    ),
                  ),
                );
              },
              child: const Text('操作菜单'),
            ),
          ),
          codeSnippet: '''// 操作表单 (Action Sheet) 模式
showModalBottomSheet(
  context: context,
  builder: (ctx) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      ListTile(title: Text('选项一'), onTap: () {}),
      ListTile(title: Text('选项二'), onTap: () {}),
    ],
  ),
);''',
        ),
      ],
    );
  }
}
