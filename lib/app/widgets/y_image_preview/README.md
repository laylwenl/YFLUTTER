# YImagePreview 图片预览组件

## 功能说明

全屏图片预览组件，支持缩放、拖拽等手势操作。

## 依赖

- `photo_view: ^0.14.0` - 核心图片查看手势组件
- `cached_network_image: ^3.3.1` - 网络图片缓存支持

## 使用方法

### 基础用法

```dart
import 'package:go_router/go_router.dart';
import 'package:y_flutter/app/widgets/y_image_preview/y_image_preview.dart';

// 使用 GoRouter 进行全屏预览跳转
void openPreview(BuildContext context) {
  context.push(
    '/image-preview',
    extra: 'https://example.com/image.jpg',
  );
}
```

### 组件内直接调用

```dart
// 直接作为页面或弹窗内容返回
return const YImagePreview(
  imageUrl: 'https://example.com/image.jpg',
);
```

## 参数说明

| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| imageUrl | String | 是 | 待预览图片的 URL 地址 |

## 功能特性

- ✅ **双指缩放**：支持平滑的手势缩放体验
- ✅ **拖拽交互**：缩放状态下支持自由拖拽查看细节
- ✅ **加载优化**：内置加载进度条与错误占位图
- ✅ **全屏沉浸**：黑色背景全屏显示，突出图片内容
- ✅ **返回控制**：左上角内置返回按钮，支持物理返回键

## 定制化说明

如需支持多图预览（画廊模式），请使用配套的 `YGalleryPreview` 组件。
