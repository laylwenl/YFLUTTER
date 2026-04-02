# YStepper 步进器

数值精确调整组件。

## 组件说明

YStepper 是 Y-Design 的步进器组件。用于整数数值的精确调整，通过加减按钮控制数值变化。

## 参数说明

| 参数 | 类型 | 默认值 | 是否必需 | 说明 |
| :--- | :--- | :--- | :--- | :--- |
| value | int | - | 是 | 当前数值 |
| onChanged | ValueChanged\<int\>? | null | 否 | 数值改变时的回调 |
| min | int? | null | 否 | 最小值 |
| max | int? | null | 否 | 最大值 |
| step | int | 1 | 否 | 每次增减的步长 |
| isDisabled | bool | false | 否 | 是否禁用 |

## 代码示例

### 基础用法
```dart
int count = 0;

YStepper(
  value: count,
  onChanged: (value) {
    setState(() => count = value);
  },
)
```

### 设置范围
```dart
YStepper(
  value: 5,
  min: 0,
  max: 10,
  onChanged: (value) {},
)
```

### 自定义步长
```dart
YStepper(
  value: 0,
  step: 5,
  onChanged: (value) {},
)
```

### 禁用状态
```dart
YStepper(
  value: 10,
  isDisabled: true,
)
```

### 购物车示例
```dart
class CartItem extends StatefulWidget {
  @override
  State<CartItem> createState() => _CartItemState();
}

class _CartItemState extends State<CartItem> {
  int quantity = 1;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text('数量：'),
        YStepper(
          value: quantity,
          min: 1,
          max: 99,
          onChanged: (value) {
            setState(() => quantity = value);
          },
        ),
      ],
    );
  }
}
```

## 使用场景

- 购物车数量调整
- 表单数值输入
- 参数配置
- 计数器

## 注意事项

- 只支持整数，如需小数请使用 YInputNumber
- 达到最小值时减号按钮禁用
- 达到最大值时加号按钮禁用
- 组件宽度固定为 100px，高度 32px
- 支持深色模式自动适配
