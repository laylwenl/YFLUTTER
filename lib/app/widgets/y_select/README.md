# YSelect 下拉选择

下拉选择组件。

## 组件说明

YSelect 是 Y-Design 的下拉选择组件。用于在多个选项中选择一个，基于 DropdownButton 实现统一样式。

## 参数说明

| 参数 | 类型 | 默认值 | 是否必需 | 说明 |
| :--- | :--- | :--- | :--- | :--- |
| options | List\<String\> | - | 是 | 选项列表 |
| value | String? | null | 否 | 当前选中的值 |
| onChanged | ValueChanged\<String\>? | null | 否 | 选中项改变时的回调 |
| placeholder | String | '请选择' | 否 | 占位符文本 |
| isDisabled | bool | false | 否 | 是否禁用 |

## 代码示例

### 基础用法
```dart
String? selectedCity;

YSelect(
  options: ['北京', '上海', '广州', '深圳'],
  value: selectedCity,
  onChanged: (value) {
    setState(() => selectedCity = value);
  },
)
```

### 自定义占位符
```dart
YSelect(
  options: ['选项 1', '选项 2', '选项 3'],
  placeholder: '请选择选项',
  onChanged: (value) {},
)
```

### 禁用状态
```dart
YSelect(
  options: ['选项 1', '选项 2'],
  value: '选项 1',
  isDisabled: true,
)
```

### 表单中使用
```dart
class FormExample extends StatefulWidget {
  @override
  State<FormExample> createState() => _FormExampleState();
}

class _FormExampleState extends State<FormExample> {
  String? gender;
  String? city;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        YInput(
          label: '姓名',
          placeholder: '请输入姓名',
        ),
        SizedBox(height: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('性别', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
            SizedBox(height: 8),
            YSelect(
              options: ['男', '女'],
              value: gender,
              placeholder: '请选择性别',
              onChanged: (value) {
                setState(() => gender = value);
              },
            ),
          ],
        ),
        SizedBox(height: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('城市', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
            SizedBox(height: 8),
            YSelect(
              options: ['北京', '上海', '广州', '深圳'],
              value: city,
              placeholder: '请选择城市',
              onChanged: (value) {
                setState(() => city = value);
              },
            ),
          ],
        ),
      ],
    );
  }
}
```

## 使用场景

- 表单选项选择
- 筛选条件选择
- 配置项设置
- 分类选择

## 注意事项

- 选项列表为空时组件仍可正常显示
- 未选中时显示占位符文本
- 禁用状态下不可点击
- 下拉菜单会自动适配深色模式
- 组件宽度会自动填充父容器
