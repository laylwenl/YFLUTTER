# YForm 表单

表单容器组件。

## 组件说明

YForm 是 Y-Design 的表单组件。用于组合和管理数据输入组件，提供统一的间距。

## 参数说明

| 参数 | 类型 | 默认值 | 是否必需 | 说明 |
| :--- | :--- | :--- | :--- | :--- |
| children | List<Widget> | - | 是 | 表单项列表 |
| spacing | double | 24.0 | 否 | 表单项之间的间距 |

## 代码示例

### 基础用法
```dart
YForm(
  children: [
    YInput(
      label: '用户名',
      placeholder: '请输入用户名',
    ),
    YInput(
      label: '密码',
      placeholder: '请输入密码',
      obscureText: true,
    ),
    YButton(
      text: '提交',
      onPressed: () {},
    ),
  ],
)
```

### 自定义间距
```dart
YForm(
  spacing: 16.0,
  children: [
    YInput(label: '姓名'),
    YInput(label: '手机号'),
    YTextarea(label: '备注'),
  ],
)
```

### 完整表单示例
```dart
YForm(
  children: [
    YInput(
      label: '邮箱',
      placeholder: '请输入邮箱',
      keyboardType: TextInputType.emailAddress,
    ),
    YSelect(
      options: ['男', '女'],
      placeholder: '请选择性别',
    ),
    YDatePicker(
      label: '出生日期',
      onDateSelected: (date) {},
    ),
    YCheckbox(
      value: agreed,
      label: '同意用户协议',
      onChanged: (value) {
        setState(() => agreed = value);
      },
    ),
    YButton(
      text: '注册',
      type: YButtonType.primary,
      onPressed: () {},
    ),
  ],
)
```

## 使用场景

- 登录注册表单
- 信息填写
- 设置页面
- 数据录入

## 注意事项

- 自动为子组件添加底部间距
- 最后一个子组件也会有间距
- 可以嵌套使用
