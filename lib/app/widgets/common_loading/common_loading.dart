/*
 * @Author: 刘文龙
 * @Description: 注释
 * @Date: 2026-03-30 18:11:18
 * @LastEditors: 刘文龙
 * @LastEditTime: 2026-03-31 08:46:54
 * @FilePath: /food-app-flutter/lib/app/widgets/common_loading/common_loading.dart
 */
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';

/// 通用加载组件
class CommonLoading extends StatelessWidget {
  const CommonLoading({super.key, this.message, this.size = 40.0, this.color});

  final String? message;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final loadingColor = color ?? Theme.of(context).primaryColor;

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SpinKitFadingCircle(color: loadingColor, size: size),
          if (message != null) ...[
            const SizedBox(height: 16),
            Text(message!, style: TextStyle(fontSize: 14, color: Colors.grey[600])),
          ],
        ],
      ),
    );
  }
}

/// 列表加载更多组件
class ListLoadingMore extends StatelessWidget {
  const ListLoadingMore({super.key, this.message = '加载中...'});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SpinKitThreeBounce(color: Theme.of(context).primaryColor, size: 20.0),
            const SizedBox(height: 8),
            Text(message, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
          ],
        ),
      ),
    );
  }
}

/// 列表加载完成组件
class ListLoadingFinished extends StatelessWidget {
  const ListLoadingFinished({super.key, this.message = '已加载全部数据'});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Center(
        child: Text(message, style: TextStyle(fontSize: 12, color: Colors.grey[400])),
      ),
    );
  }
}
