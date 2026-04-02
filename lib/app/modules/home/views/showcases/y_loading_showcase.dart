import 'package:flutter/material.dart';
import 'package:y_flutter/app/widgets/y_toast/y_toast.dart';
import 'package:y_flutter/app/widgets/y_button/y_button.dart';
import 'shared_showcase.dart';

class YLoadingShowcase extends StatelessWidget {
  const YLoadingShowcase({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ShowcaseSection(
          title: '全屏加载提示 (YLoading)',
          demo: Center(
            child: YButton(
              text: '开启全屏加载 (2秒后自动关闭)',
              onPressed: () {
                YLoading.show(context, text: '拼命加载中...');
                Future.delayed(const Duration(seconds: 2), () {
                  Navigator.pop(context);
                });
              },
            ),
          ),
          codeSnippet: '''
// 基础加载中：带遮罩的全屏/局部加载
YLoading.show(
  context,
  text: '加载中...',
);

// 隐藏加载
YLoading.hide(context);

// 局部加载容器
YLoading(
  loading: _isLoading,
  child: Center(child: Text('内容已加载')),
);
''',
          params: const {
            'text': 'String — 加载中文本',
            'size': 'double — 圆形进度条大小',
            'color': 'Color — 进度条颜色',
          },
        ),
      ],
    );
  }
}
