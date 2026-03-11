# ImagePreview 图片预览组件

## 功能说明

全屏图片预览组件，支持缩放、拖拽等手势操作。

## 依赖

- `photo_view: ^0.14.0` - 图片查看器
- `cached_network_image: ^3.3.1` - 网络图片缓存

## 使用方法

### 基础用法

```dart
import 'package:get/get.dart';
import 'package:your_app/app/widgets/image_preview/image_preview.dart';

// 跳转到图片预览页面
Get.to(
  () => ImagePreview(imageUrl: 'https://example.com/image.jpg'),
  transition: Transition.fadeIn,
);
```

### 在Controller中使用

```dart
class YourController extends GetxController {
  void previewImage(String imageUrl) {
    Get.to(
      () => ImagePreview(imageUrl: imageUrl),
      transition: Transition.fadeIn,
    );
  }
}
```

## 参数说明

| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| imageUrl | String | 是 | 图片URL地址 |

## 功能特性

- ✅ 支持双指缩放
- ✅ 支持拖拽移动
- ✅ 显示加载进度
- ✅ 错误状态处理
- ✅ 黑色背景全屏显示
- ✅ 返回按钮

## 示例

```dart
// 点击图片预览
GestureDetector(
  onTap: () {
    Get.to(
      () => ImagePreview(imageUrl: 'https://example.com/image.jpg'),
      transition: Transition.fadeIn,
    );
  },
  child: Image.network('https://example.com/image.jpg'),
)
```
