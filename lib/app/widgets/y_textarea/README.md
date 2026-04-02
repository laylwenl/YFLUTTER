# YTextarea 文本域

多行文本输入组件。

## 组件说明

YTextarea 是 Y-Design 的文本域组件。用于多行文本输入，支持字数统计和行数控制。

## 参数说明

| 参数 | 类型 | 默认值 | 是否必需 | 说明 |
| :--- | :--- | :--- | :--- | :--- |
| controller | TextEditingController? | null | 否 | 文本控制器 |
| placeholder | String? | null | 否 | 占位提示文字 |
| maxLines | int | 4 | 否 | 最大行数 |
| minLines | int | 2 | 否 | 最小行数 |
| maxLength | int? | null | 否 | 最大字符数 |
| showCount | bool | true | 否 | 是否显示字数统计 |

## 代码示例

### 基础用法
```dart
YTextarea(
  placeholder: '请输入内容',
)
```

### 使用控制器
```dart
final controller = TextEditingController();

YTextarea(
  controller: controller,
  placeholder: '请输入备注',
)
```

### 限制字数
```dart
YTextarea(
  placeholder: '请输入内容',
  maxLength: 200,
  showCount: true,
)
```

### 自定义行数
```dart
YTextarea(
  placeholder: '请输入内容',
  minLines: 3,
  maxLines: 6,
)
```

## 使用场景

- 评论输入
- 备注填写
- 长文本编辑
- 反馈意见

## 注意事项

- 默认显示字数统计
- 支持深色模式自动适配
- 自动处理焦点状态
