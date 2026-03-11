# CommonNetworkImage 网络图片组件

## 功能说明

通用网络图片组件，支持缓存、占位符、错误处理等功能。

## 依赖

- `cached_network_image: ^3.3.1` - 网络图片缓存

## 使用方法

### 基础用法

```dart
import 'package:your_app/app/widgets/common_network_image/common_network_image.dart';

CommonNetworkImage(
  imageUrl: 'https://example.com/image.jpg',
  width: 100,
  height: 100,
)
```

### 自定义样式

```dart
CommonNetworkImage(
  imageUrl: 'https://example.com/image.jpg',
  width: 200,
  height: 150,
  fit: BoxFit.cover,
  borderRadius: 12,
  placeholder: Center(
    child: CircularProgressIndicator(),
  ),
  errorWidget: Icon(Icons.error),
)
```

## 参数说明

| 参数 | 类型 | 必填 | 默认值 | 说明 |
|------|------|------|--------|------|
| imageUrl | String | 是 | - | 图片URL |
| width | double? | 否 | null | 宽度 |
| height | double? | 否 | null | 高度 |
| fit | BoxFit? | 否 | BoxFit.cover | 填充方式 |
| borderRadius | double? | 否 | 0 | 圆角半径 |
| placeholder | Widget? | 否 | null | 加载占位符 |
| errorWidget | Widget? | 否 | null | 错误占位符 |

## 功能特性

- ✅ 自动缓存网络图片
- ✅ 加载占位符
- ✅ 错误状态处理
- ✅ 支持圆角
- ✅ 灵活的尺寸配置

## 示例

```dart
// 圆形头像
CommonNetworkImage(
  imageUrl: user.avatar,
  width: 50,
  height: 50,
  borderRadius: 25,
  fit: BoxFit.cover,
)

// 带占位符的图片
CommonNetworkImage(
  imageUrl: product.image,
  width: double.infinity,
  height: 200,
  fit: BoxFit.cover,
  placeholder: Container(
    color: Colors.grey[200],
    child: Center(
      child: CircularProgressIndicator(),
    ),
  ),
  errorWidget: Container(
    color: Colors.grey[200],
    child: Icon(Icons.broken_image, size: 48),
  ),
)
```
