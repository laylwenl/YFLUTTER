# YText 文本

统一的文本展示组件。

## 组件说明

YText 是 Y-Design 的文本组件。提供多种预设的文本颜色类型，简化文本样式的使用。

## 参数说明

| 参数 | 类型 | 默认值 | 是否必需 | 说明 |
| :--- | :--- | :--- | :--- | :--- |
| text | String | - | 是 | 文本内容 |
| type | YTextType | YTextType.body | 否 | 文本类型 |
| fontSize | double? | null | 否 | 字体大小 |
| fontWeight | FontWeight? | null | 否 | 字体粗细 |
| maxLines | int? | null | 否 | 最大行数 |
| overflow | TextOverflow? | null | 否 | 溢出处理方式 |
| textAlign | TextAlign? | null | 否 | 文本对齐方式 |

## 枚举类型

### YTextType
- `body` - 正文文本（默认）
- `secondary` - 次要文本（灰色）
- `success` - 成功文本（绿色）
- `warning` - 警告文本（橙色）
- `error` - 错误文本（红色）
- `primary` - 主题色文本（蓝色）

## 代码示例

### 基础用法
```dart
YText('这是一段文本')
```

### 不同类型
```dart
YText('正文文本', type: YTextType.body)
YText('次要文本', type: YTextType.secondary)
YText('成功提示', type: YTextType.success)
YText('警告提示', type: YTextType.warning)
YText('错误提示', type: YTextType.error)
YText('主题色文本', type: YTextType.primary)
```

### 自定义样式
```dart
YText(
  '自定义文本',
  fontSize: 18,
  fontWeight: FontWeight.bold,
)
```

### 文本溢出
```dart
YText(
  '这是一段很长的文本内容...',
  maxLines: 2,
  overflow: TextOverflow.ellipsis,
)
```

## 使用场景

- 正文内容展示
- 状态文本提示
- 标题和副标题
- 任何需要文本展示的场景

## 注意事项

- type 会自动设置对应的颜色
- fontSize 和 fontWeight 会覆盖默认样式
- 支持深色模式自动适配
