# YButton 按钮

常用的操作按钮组件，支持多种类型、尺寸和状态。

## 组件说明

YButton 是 Y-Design 的基础按钮组件。支持主要按钮、轮廓按钮、文本按钮和危险按钮四种类型，提供小、中、大三种尺寸，并内置加载状态和禁用状态的视觉反馈。点击时会触发触觉反馈，提升用户体验。

## 参数说明

| 参数 | 类型 | 默认值 | 是否必需 | 说明 |
| :--- | :--- | :--- | :--- | :--- |
| text | String | - | 是 | 按钮文字 |
| onPressed | VoidCallback? | - | 是 | 点击回调，为 null 时按钮不可点击 |
| type | YButtonType | YButtonType.primary | 否 | 按钮类型：primary(主要)、outline(轮廓)、text(文本)、danger(危险) |
| size | YButtonSize | YButtonSize.medium | 否 | 按钮尺寸：small(小)、medium(中)、large(大) |
| icon | IconData? | null | 否 | 前置图标 |
| isLoading | bool | false | 否 | 是否显示加载状态 |
| isDisabled | bool | false | 否 | 是否禁用按钮 |
| isBlock | bool | false | 否 | 是否为块级按钮（宽度占满父容器） |
| width | double? | null | 否 | 自定义按钮宽度 |
| height | double? | null | 否 | 自定义按钮高度 |

## 枚举类型

### YButtonType
- `primary` - 主要按钮，蓝色背景
- `outline` - 轮廓按钮，透明背景带边框
- `text` - 文本按钮，无背景无边框
- `danger` - 危险按钮，红色背景

### YButtonSize
- `small` - 小尺寸：高度 32px，字号 12px
- `medium` - 中尺寸：高度 40px，字号 14px
- `large` - 大尺寸：高度 48px，字号 16px

## 代码示例

### 基础用法
```dart
YButton(
  text: '主要按钮',
  onPressed: () => print('点击了按钮'),
)
```

### 不同类型
```dart
// 主要按钮
YButton(
  text: '主要按钮',
  type: YButtonType.primary,
  onPressed: () {},
)

// 轮廓按钮
YButton(
  text: '轮廓按钮',
  type: YButtonType.outline,
  onPressed: () {},
)

// 文本按钮
YButton(
  text: '文本按钮',
  type: YButtonType.text,
  onPressed: () {},
)

// 危险按钮
YButton(
  text: '删除',
  type: YButtonType.danger,
  onPressed: () {},
)
```

### 不同尺寸
```dart
YButton(
  text: '小按钮',
  size: YButtonSize.small,
  onPressed: () {},
)

YButton(
  text: '中按钮',
  size: YButtonSize.medium,
  onPressed: () {},
)

YButton(
  text: '大按钮',
  size: YButtonSize.large,
  onPressed: () {},
)
```

### 带图标
```dart
YButton(
  text: '搜索',
  icon: Icons.search,
  onPressed: () {},
)
```

### 加载状态
```dart
YButton(
  text: '提交中',
  isLoading: true,
  onPressed: () {},
)
```

### 禁用状态
```dart
YButton(
  text: '禁用按钮',
  isDisabled: true,
  onPressed: () {},
)
```

### 块级按钮
```dart
YButton(
  text: '块级按钮',
  isBlock: true,
  onPressed: () {},
)
```

## 使用场景

- 表单提交、确认操作
- 页面导航、跳转
- 危险操作（删除、清空等）
- 次要操作（取消、返回等）

## 注意事项

- 加载状态和禁用状态下按钮不可点击
- 点击时会触发轻触觉反馈（HapticFeedback.lightImpact）
- 块级按钮会占满父容器宽度
- 自定义宽高会覆盖默认尺寸设置
