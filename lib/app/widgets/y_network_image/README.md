# YNetworkImage 网络图片

网络图片加载组件，支持缓存和占位。

## 组件说明

YNetworkImage 是基于 CachedNetworkImage 封装的网络图片加载组件。支持图片缓存、加载占位、错误提示和圆角等功能，提升图片加载体验。

## 参数说明

| 参数 | 类型 | 默认值 | 是否必需 | 说明 |
| :--- | :--- | :--- | :--- | :--- |
| imageUrl | String | - | 是 | 图片 URL |
| fit | BoxFit | BoxFit.cover | 否 | 图片填充方式 |
| width | double? | null | 否 | 图片宽度 |
| height | double? | null | 否 | 图片高度 |
| borderRadius | BorderRadius? | null | 否 | 圆角半径 |
| errorText | String | '图片加载失败' | 否 | 加载失败时的提示文字 |

## 代码示例

### 基础用法
```dart
YNetworkImage(
  imageUrl: 'https://example.com/image.jpg',
)
```

### 指定尺寸
```dart
YNetworkImage(
  imageUrl: 'https://example.com/image.jpg',
  width: 200,
  height: 200,
)
```

### 圆角图片
```dart
YNetworkImage(
  imageUrl: 'https://example.com/image.jpg',
  width: 100,
  height: 100,
  borderRadius: BorderRadius.circular(8),
)
```

### 圆形图片
```dart
YNetworkImage(
  imageUrl: 'https://example.com/avatar.jpg',
  width: 80,
  height: 80,
  borderRadius: BorderRadius.circular(40),
  fit: BoxFit.cover,
)
```

### 不同填充方式
```dart
// 覆盖填充
YNetworkImage(
  imageUrl: 'https://example.com/image.jpg',
  fit: BoxFit.cover,
)

// 包含填充
YNetworkImage(
  imageUrl: 'https://example.com/image.jpg',
  fit: BoxFit.contain,
)
```

### 自定义错误提示
```dart
YNetworkImage(
  imageUrl: 'https://example.com/image.jpg',
  errorText: '图片不存在',
)
```

### 在列表中使用
```dart
ListView.builder(
  itemCount: images.length,
  itemBuilder: (context, index) {
    return YNetworkImage(
      imageUrl: images[index],
      width: double.infinity,
      height: 200,
      fit: BoxFit.cover,
    );
  },
)
```

## 使用场景

- 商品图片展示
- 用户头像
- 新闻配图
- 相册图片

## 注意事项

- 图片会自动缓存，提升加载速度
- 加载中显示灰色占位背景和加载指示器
- 加载失败显示错误图标和提示文字
- 需要在 pubspec.yaml 中添加 cached_network_image 依赖
- borderRadius 会使用 ClipRRect 裁剪图片
