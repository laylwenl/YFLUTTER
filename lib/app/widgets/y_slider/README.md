# YSlider 滑块

数值选择滑块组件。

## 组件说明

YSlider 是 Y-Design 的滑块组件。用于在一个范围内选择数值。

## 参数说明

| 参数 | 类型 | 默认值 | 是否必需 | 说明 |
| :--- | :--- | :--- | :--- | :--- |
| value | double | - | 是 | 当前值 |
| onChanged | ValueChanged<double>? | - | 是 | 值改变回调 |
| min | double | 0 | 否 | 最小值 |
| max | double | 100 | 否 | 最大值 |
| isDisabled | bool | false | 否 | 是否禁用 |

## 代码示例

### 基础用法
```dart
double sliderValue = 50;

YSlider(
  value: sliderValue,
  onChanged: (value) {
    setState(() {
      sliderValue = value;
    });
  },
)
```

### 自定义范围
```dart
YSlider(
  value: sliderValue,
  min: 0,
  max: 200,
  onChanged: (value) {
    setState(() {
      sliderValue = value;
    });
  },
)
```

### 禁用状态
```dart
YSlider(
  value: 50,
  onChanged: null,
  isDisabled: true,
)
```

### 带标签显示
```dart
Column(
  children: [
    Text('音量: ${sliderValue.toInt()}'),
    YSlider(
      value: sliderValue,
      onChanged: (value) {
        setState(() {
          sliderValue = value;
        });
      },
    ),
  ],
)
```

## 使用场景

- 音量调节
- 亮度调节
- 价格范围选择
- 进度设置

## 注意事项

- 值的范围由 min 和 max 控制
- 禁用状态下无法拖动
- 支持深色模式自动适配
