# CommonNetworkImage

通用网络图片加载组件，基于 `cached_network_image` 封装，提供统一的缓存、占位和错误状态处理。

## 特性

- 自动本地磁盘缓存，相同 URL 不重复下载
- 加载中显示 Shimmer 骨架屏占位
- 加载失败显示统一的错误提示
- 支持圆角、尺寸、填充模式等自定义

## 使用示例

```dart
// 基础用法
CommonNetworkImage(
  imageUrl: 'https://example.com/photo.jpg',
)

// 固定尺寸 + 圆角
CommonNetworkImage(
  imageUrl: 'https://example.com/avatar.jpg',
  width: 80,
  height: 80,
  borderRadius: BorderRadius.circular(40), // 圆形头像
)

// 自定义填充模式
CommonNetworkImage(
  imageUrl: 'https://example.com/banner.jpg',
  width: double.infinity,
  height: 200,
  fit: BoxFit.cover,
)
```

## 参数说明

| 参数 | 类型 | 默认值 | 说明 |
|------|------|--------|------|
| `imageUrl` | `String` | **必填** | 图片 URL |
| `width` | `double?` | - | 宽度 |
| `height` | `double?` | - | 高度 |
| `fit` | `BoxFit` | `BoxFit.cover` | 图片填充模式 |
| `borderRadius` | `BorderRadius?` | - | 圆角 |
| `errorText` | `String` | `'图片加载失败'` | 加载失败提示文字 |
