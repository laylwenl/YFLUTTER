# YBadge 徽标

徽标数字组件。

## 组件说明

YBadge 是 Y-Design 的徽标组件。用于展示未读消息数量或状态点。

## 参数说明

| 参数 | 类型 | 默认值 | 是否必需 | 说明 |
| :--- | :--- | :--- | :--- | :--- |
| count | int? | null | 否 | 徽标数字 |
| dot | bool | false | 否 | 是否显示为小红点 |
| child | Widget? | null | 否 | 被包裹的子组件 |
| overflowCount | int | 99 | 否 | 最大显示数字 |

## 代码示例

### 基础用法
```dart
YBadge(
  count: 5,
  child: Icon(Icons.notifications),
)
```

### 小红点
```dart
YBadge(
  dot: true,
  child: Icon(Icons.message),
)
```

### 超出最大值
```dart
YBadge(
  count: 150,
  overflowCount: 99,
  child: Icon(Icons.mail),
)
```

### 独立使用
```dart
YBadge(count: 10)
```

## 使用场景

- 消息提醒
- 未读数量
- 状态标识
- 通知角标

## 注意事项

- count 为 0 时不显示
- 超过 overflowCount 显示为 "99+"
- dot 模式下忽略 count
- 自动定位在子组件右上角
