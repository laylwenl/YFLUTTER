# YIcon 图标

统一的图标展示组件。

## 组件说明

YIcon 是 Y-Design 的图标组件。基于 Material Icons 封装，提供统一的图标展示方式。

## 参数说明

| 参数 | 类型 | 默认值 | 是否必需 | 说明 |
| :--- | :--- | :--- | :--- | :--- |
| icon | IconData | - | 是 | 图标数据 |
| size | double | 20.0 | 否 | 图标大小 |
| color | Color? | null | 否 | 图标颜色，未指定则使用主题色 |

## 代码示例

### 基础用法
```dart
YIcon(Icons.home)
```

### 自定义大小
```dart
YIcon(
  Icons.search,
  size: 32,
)
```

### 自定义颜色
```dart
YIcon(
  Icons.favorite,
  color: Colors.red,
)
```

### 在按钮中使用
```dart
YButton(
  text: '搜索',
  icon: Icons.search,
  onPressed: () {},
)
```

## 使用场景

- 按钮图标
- 列表图标
- 导航图标
- 状态图标

## 注意事项

- 基于 Material Icons
- 未指定颜色时使用主题图标颜色
- 支持深色模式自动适配
