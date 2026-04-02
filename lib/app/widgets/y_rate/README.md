# YRate 评分

评分组件。

## 组件说明

YRate 是 Y-Design 的评分组件。用于等级评定，支持半星显示。

## 参数说明

| 参数 | 类型 | 默认值 | 是否必需 | 说明 |
| :--- | :--- | :--- | :--- | :--- |
| value | double | - | 是 | 当前评分值 |
| onChanged | ValueChanged<double>? | null | 否 | 评分改变回调 |
| count | int | 5 | 否 | 星星总数 |
| isDisabled | bool | false | 否 | 是否禁用 |
| size | double | 20.0 | 否 | 星星大小 |

## 代码示例

### 基础用法
```dart
double rating = 3.0;

YRate(
  value: rating,
  onChanged: (value) {
    setState(() {
      rating = value;
    });
  },
)
```

### 只读模式
```dart
YRate(
  value: 4.5,
  isDisabled: true,
)
```

### 自定义星星数量
```dart
YRate(
  value: rating,
  count: 10,
  onChanged: (value) {
    setState(() {
      rating = value;
    });
  },
)
```

### 自定义大小
```dart
YRate(
  value: rating,
  size: 32.0,
  onChanged: (value) {
    setState(() {
      rating = value;
    });
  },
)
```

## 使用场景

- 商品评价
- 服务评分
- 内容评级
- 满意度调查

## 注意事项

- 支持半星显示
- 点击星星设置整数评分
- 禁用状态下仅用于展示
