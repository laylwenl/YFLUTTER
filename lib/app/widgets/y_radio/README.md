# YRadio 单选框

单选框组件。

## 组件说明

YRadio 是 Y-Design 的单选框组件。用于在多个选项中选择一个。

## 参数说明

| 参数 | 类型 | 默认值 | 是否必需 | 说明 |
| :--- | :--- | :--- | :--- | :--- |
| value | dynamic | - | 是 | 当前选项的值 |
| groupValue | dynamic | - | 是 | 选中的值 |
| onChanged | ValueChanged<dynamic>? | null | 否 | 值改变回调 |
| label | String? | null | 否 | 标签文字 |
| isDisabled | bool | false | 否 | 是否禁用 |

## 代码示例

### 基础用法
```dart
String selectedValue = 'option1';

YRadio(
  value: 'option1',
  groupValue: selectedValue,
  onChanged: (value) {
    setState(() {
      selectedValue = value;
    });
  },
)
```

### 带标签
```dart
YRadio(
  value: 'male',
  groupValue: gender,
  label: '男',
  onChanged: (value) {
    setState(() {
      gender = value;
    });
  },
)
```

### 单选组
```dart
Column(
  children: [
    YRadio(
      value: 'option1',
      groupValue: selectedValue,
      label: '选项一',
      onChanged: (value) => setState(() => selectedValue = value),
    ),
    YRadio(
      value: 'option2',
      groupValue: selectedValue,
      label: '选项二',
      onChanged: (value) => setState(() => selectedValue = value),
    ),
    YRadio(
      value: 'option3',
      groupValue: selectedValue,
      label: '选项三',
      onChanged: (value) => setState(() => selectedValue = value),
    ),
  ],
)
```

### 禁用状态
```dart
YRadio(
  value: 'disabled',
  groupValue: selectedValue,
  label: '禁用选项',
  isDisabled: true,
)
```

## 使用场景

- 表单选择
- 设置选项
- 问卷调查
- 单选题

## 注意事项

- value 和 groupValue 相等时显示为选中状态
- 所有同组的单选框应使用相同的 groupValue
- 禁用状态下无法点击
