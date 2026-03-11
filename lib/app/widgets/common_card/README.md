# CommonCard 通用卡片组件

## 功能说明

通用卡片容器组件，提供统一的卡片样式和布局。

## 使用方法

### 基础用法

```dart
import 'package:your_app/app/widgets/common_card/common_card.dart';

CommonCard(
  child: Text('卡片内容'),
)
```

### 自定义样式

```dart
CommonCard(
  padding: EdgeInsets.all(16),
  margin: EdgeInsets.all(12),
  borderRadius: 12,
  backgroundColor: Colors.white,
  shadowColor: Colors.black12,
  elevation: 2,
  child: Column(
    children: [
      Text('标题'),
      Text('内容'),
    ],
  ),
)
```

## 参数说明

| 参数 | 类型 | 必填 | 默认值 | 说明 |
|------|------|------|--------|------|
| child | Widget | 是 | - | 卡片内容 |
| padding | EdgeInsets? | 否 | EdgeInsets.all(16) | 内边距 |
| margin | EdgeInsets? | 否 | EdgeInsets.zero | 外边距 |
| borderRadius | double? | 否 | 8 | 圆角半径 |
| backgroundColor | Color? | 否 | Colors.white | 背景色 |
| shadowColor | Color? | 否 | Colors.black12 | 阴影颜色 |
| elevation | double? | 否 | 1 | 阴影高度 |

## 功能特性

- ✅ 统一的卡片样式
- ✅ 可自定义圆角、阴影
- ✅ 灵活的内外边距
- ✅ 支持自定义背景色

## 示例

```dart
CommonCard(
  margin: EdgeInsets.all(12),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        '卡片标题',
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
      SizedBox(height: 8),
      Text('卡片内容描述'),
    ],
  ),
)
```
