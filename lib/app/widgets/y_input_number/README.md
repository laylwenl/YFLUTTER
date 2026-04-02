# YInputNumber 数字输入

数字输入组件，支持步进调整。

## 组件说明

YInputNumber 是 Y-Design 的数字输入组件。通过加减按钮调整数值，支持设置最小值、最大值、步长和精度。

## 参数说明

| 参数 | 类型 | 默认值 | 是否必需 | 说明 |
| :--- | :--- | :--- | :--- | :--- |
| value | double | - | 是 | 当前数值 |
| onChanged | ValueChanged\<double\>? | - | 是 | 数值改变时的回调 |
| min | double? | null | 否 | 最小值 |
| max | double? | null | 否 | 最大值 |
| step | double | 1 | 否 | 每次增减的步长 |
| precision | int | 0 | 否 | 数值精度（小数位数） |
| isDisabled | bool | false | 否 | 是否禁用 |

## 代码示例

### 基础用法
```dart
double count = 0;

YInputNumber(
  value: count,
  onChanged: (value) {
    setState(() => count = value);
  },
)
```

### 设置范围
```dart
YInputNumber(
  value: 5,
  min: 0,
  max: 10,
  onChanged: (value) {},
)
```

### 自定义步长
```dart
YInputNumber(
  value: 0,
  step: 5,
  onChanged: (value) {},
)
```

### 小数精度
```dart
YInputNumber(
  value: 3.14,
  step: 0.1,
  precision: 2,
  onChanged: (value) {},
)
```

### 禁用状态
```dart
YInputNumber(
  value: 10,
  isDisabled: true,
  onChanged: (value) {},
)
```

### 购物车数量选择
```dart
class CartItem extends StatefulWidget {
  @override
  State<CartItem> createState() => _CartItemState();
}

class _CartItemState extends State<CartItem> {
  double quantity = 1;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text('数量：'),
        YInputNumber(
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

- 达到最小值时减号按钮禁用
- 达到最大值时加号按钮禁用
- 数值会根据 precision 格式化显示
- 组件宽度固定为 120px，高度 32px
- 支持深色模式自动适配

---

# YSwitch 开关

开关切换组件。

## 组件说明

YSwitch 是 Y-Design 的开关组件。用于两种状态的切换，如开/关、启用/禁用等。

## 参数说明

| 参数 | 类型 | 默认值 | 是否必需 | 说明 |
| :--- | :--- | :--- | :--- | :--- |
| value | bool | - | 是 | 开关状态 |
| onChanged | ValueChanged\<bool\>? | null | 否 | 状态改变时的回调 |
| isDisabled | bool | false | 否 | 是否禁用 |

## 代码示例

### 基础用法
```dart
bool enabled = false;

YSwitch(
  value: enabled,
  onChanged: (value) {
    setState(() => enabled = value);
  },
)
```

### 禁用状态
```dart
YSwitch(
  value: true,
  isDisabled: true,
)
```

### 在列表中使用
```dart
YCell(
  title: '消息通知',
  rightIcon: YSwitch(
    value: notificationEnabled,
    onChanged: (value) {
      setState(() => notificationEnabled = value);
    },
  ),
)
```

## 使用场景

- 设置项开关
- 功能启用/禁用
- 状态切换
- 权限控制

## 注意事项

- 开启状态显示主题色
- 禁用状态下不会触发 onChanged
- 适合配合 YCell 在设置页面中使用
