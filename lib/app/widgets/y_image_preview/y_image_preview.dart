import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

/// 图片预览页面
/// 
/// 使用 Material 原生 [InteractiveViewer] 实现缩放和平移功能
class YImagePreview extends StatelessWidget {
  const YImagePreview({required this.imageUrl, super.key});
  
  final String imageUrl;

  /// 判断是否为本地文件
  bool get isLocalFile {
    return imageUrl.startsWith('file://') ||
        imageUrl.startsWith('/') ||
        !imageUrl.startsWith('http');
  }

  /// 获取图片提供者
  ImageProvider get imageProvider {
    if (isLocalFile) {
      // 本地文件，移除 file:// 前缀
      final path = imageUrl.startsWith('file://')
          ? imageUrl.substring(7)
          : imageUrl;
      return FileImage(File(path));
    } else {
      // 网络图片
      return CachedNetworkImageProvider(imageUrl);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: Center(
        child: InteractiveViewer(
          minScale: 1.0,
          maxScale: 3.0,
          child: isLocalFile
              ? Image(
                  image: imageProvider,
                  fit: BoxFit.contain,
                  errorBuilder: _buildError,
                )
              : CachedNetworkImage(
                  imageUrl: imageUrl,
                  fit: BoxFit.contain,
                  placeholder: (context, url) => const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  ),
                  errorWidget: (context, url, dynamic error) => _buildError(context, error, null),
                ),
        ),
      ),
    );
  }

  Widget _buildError(BuildContext context, Object error, StackTrace? stackTrace) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 64, color: Colors.white54),
          SizedBox(height: 16),
          Text(
            '图片加载失败',
            style: TextStyle(color: Colors.white54, fontSize: 14),
          ),
        ],
      ),
    );
  }
}
