# YAvatar 头像

用户头像展示组件，支持图片、文字和图标三种展示方式。

## 组件说明

YAvatar 是 Y-Design 的头像组件。支持网络图片、文字首字母和图标三种展示方式，提供圆形和方形两种形状。当图片加载失败时会自动显示占位图标。

## 参数说明

| 参数 | 类型 | 默认值 | 是否必需 | 说明 |
| :--- | :--- | :--- | :--- | :--- |
| url | String? | null | 否 | 头像图片 URL（网络地址） |
| text | String? | null | 否 | 文字头像，显示首字母 |
| icon | IconData? | null | 否 | 图标头像 |
| size | double | 40.0 | 否 | 头像尺寸（宽高相等） |
| shape | YAvatarShape | YAvatarShape.circle | 否 | 头像形状：circle(圆形)、square(方形) |

## 枚举类型

### YAvatarShape
- `circle` - 圆形头像
- `square` - 方形头像（带圆角）

## 代码示例

### 图片头像
```dart
YAvatar(
  url: 'https://example.com/avatar.jpg',
  size: 48,
)
```

### 文字头像
```dart
YAvatar(
  text: '张三',
  size: 40,
)
```

### 图标头像
```dart
YAvatar(
  icon: Icons.person,
  size: 40,
)
```

### 方形头像
```dart
YAvatar(
  url: 'https://example.com/avatar.jpg',
  shape: YAvatarShape.square,
  size: 48,
)
```

### 不同尺寸
```dart
// 小头像
YAvatar(text: 'A', size: 32)

// 中头像
YAvatar(text: 'B', size: 40)

// 大头像
YAvatar(text: 'C', size: 64)
```

## 使用场景

- 用户个人信息展示
- 评论列表头像
- 联系人列表
- 群组成员展示

## 注意事项

- 优先级：url > text > icon > 默认占位图
- 文字头像只显示第一个字符的大写形式
- 图片加载失败会自动显示默认占位图标
- 图标和文字大小会根据头像尺寸自动调整
