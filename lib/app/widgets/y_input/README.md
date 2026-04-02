# YInput 输入框

文本输入组件。

## 组件说明

YInput 是 Y-Design 的输入框组件。提供统一的输入框样式，支持标签、占位符、前后缀图标、清除按钮、字数统计等功能。

## 参数说明

| 参数 | 类型 | 默认值 | 是否必需 | 说明 |
| :--- | :--- | :--- | :--- | :--- |
| controller | TextEditingController? | null | 否 | 输入框控制器 |
| placeholder | String? | null | 否 | 占位符文本 |
| label | String? | null | 否 | 输入框标签（显示在上方） |
| prefixIcon | Widget? | null | 否 | 前缀图标 |
| suffixIcon | Widget? | null | 否 | 后缀图标 |
| onChanged | ValueChanged\<String\>? | null | 否 | 输入内容改变时的回调 |
| onSubmitted | ValueChanged\<String\>? | null | 否 | 提交时的回调（按回车键） |
| keyboardType | TextInputType | TextInputType.text | 否 | 键盘类型 |
| obscureText | bool | false | 否 | 是否隐藏输入内容（密码输入） |
| readOnly | bool | false | 否 | 是否只读 |
| showClear | bool | true | 否 | 是否显示清除按钮 |
| maxLength | int? | null | 否 | 最大输入长度 |
| showCount | bool | false | 否 | 是否显示字数统计 |

## 代码示例

### 基础用法
```dart
YInput(
  placeholder: '请输入内容',
)
```

### 带标签
```dart
YInput(
  label: '用户名',
  placeholder: '请输入用户名',
)
```

### 带图标
```dart
YInput(
  placeholder: '请输入手机号',
  prefixIcon: Icon(Icons.phone),
)
```

### 密码输入
```dart
YInput(
  label: '密码',
  placeholder: '请输入密码',
  obscureText: true,
  prefixIcon: Icon(Icons.lock),
)
```

### 受控输入
```dart
class MyForm extends StatefulWidget {
  @override
  State<MyForm> createState() => _MyFormState();
}

class _MyFormState extends State<MyForm> {
  final TextEditingController _controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return YInput(
      controller: _controller,
      placeholder: '请输入内容',
      onChanged: (value) {
        print('输入内容：$value');
      },
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
```

### 限制长度和字数统计
```dart
YInput(
  placeholder: '请输入备注',
  maxLength: 100,
  showCount: true,
)
```

### 不同键盘类型
```dart
// 数字键盘
YInput(
  placeholder: '请输入手机号',
  keyboardType: TextInputType.phone,
)

// 邮箱键盘
YInput(
  placeholder: '请输入邮箱',
  keyboardType: TextInputType.emailAddress,
)
```

### 只读输入框
```dart
YInput(
  placeholder: '只读内容',
  readOnly: true,
  controller: TextEditingController(text: '不可编辑'),
)
```

## 使用场景

- 表单数据录入
- 搜索输入
- 用户信息填写
- 评论输入

## 注意事项

- showClear 为 true 且有 controller 时会显示清除按钮
- 清除按钮点击后会清空输入内容并触发 onChanged
- 聚焦时边框变为主题色
- 支持深色模式自动适配
