# YCheckbox 复选框

多选框组件，用于在多个选项中选择多个。

## 组件说明

YCheckbox 是 Y-Design 的复选框组件。支持单独使用或配合标签文字使用，提供选中、未选中和禁用三种状态。

## 参数说明

| 参数 | 类型 | 默认值 | 是否必需 | 说明 |
| :--- | :--- | :--- | :--- | :--- |
| value | bool | - | 是 | 是否选中 |
| onChanged | ValueChanged\<bool\>? | null | 否 | 选中状态改变时的回调 |
| label | String? | null | 否 | 复选框标签文字 |
| isDisabled | bool | false | 否 | 是否禁用 |

## 代码示例

### 基础用法
```dart
bool checked = false;

YCheckbox(
  value: checked,
  onChanged: (value) {
    setState(() => checked = value);
  },
)
```

### 带标签
```dart
YCheckbox(
  value: true,
  label: '同意用户协议',
  onChanged: (value) {},
)
```

### 禁用状态
```dart
YCheckbox(
  value: true,
  label: '已禁用',
  isDisabled: true,
)
```

### 复选框组
```dart
class CheckboxGroupExample extends StatefulWidget {
  @override
  State<CheckboxGroupExample> createState() => _CheckboxGroupExampleState();
}

class _CheckboxGroupExampleState extends State<CheckboxGroupExample> {
  List<String> selectedItems = [];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        YCheckbox(
          value: selectedItems.contains('apple'),
          label: '苹果',
          onChanged: (value) {
            setState(() {
              if (value) {
                selectedItems.add('apple');
              } else {
                selectedItems.remove('apple');
              }
            });
          },
        ),
        YCheckbox(
          value: selectedItems.contains('banana'),
          label: '香蕉',
          onChanged: (value) {
            setState(() {
              if (value) {
                selectedItems.add('banana');
              } else {
                selectedItems.remove('banana');
              }
            });
          },
        ),
      ],
    );
  }
}
```

## 使用场景

- 表单多选项
- 用户协议勾选
- 批量操作选择
- 设置项开关

## 注意事项

- value 必须由外部状态管理
- 禁用状态下不会触发 onChanged 回调
- 点击标签文字也会触发选中状态切换
- 支持深色模式自动适配
