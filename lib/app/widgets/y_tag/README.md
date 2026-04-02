# YTag 标签

标记和分类的标签组件。

## 组件说明

YTag 是 Y-Design 的标签组件。用于标记和分类，支持多种颜色类型和尺寸。

## 参数说明

| 参数 | 类型 | 默认值 | 是否必需 | 说明 |
| :--- | :--- | :--- | :--- | :--- |
| text | String | - | 是 | 标签文字 |
| type | YAlertType | YAlertType.info | 否 | 标签类型：info、success、warning、error |
| size | YTagSize | YTagSize.medium | 否 | 标签尺寸：small、medium、large |
| isOutline | bool | false | 否 | 是否为轮廓样式 |

## 枚举类型

### YTagSize
- `small` - 小尺寸
- `medium` - 中尺寸
- `large` - 大尺寸

## 代码示例

### 基础用法
```dart
YTag('默认标签')
```

### 不同类型
```dart
YTag('信息', type: YAlertType.info)
YTag('成功', type: YAlertType.success)
YTag('警告', type: YAlertType.warning)
YTag('错误', type: YAlertType.error)
```

### 不同尺寸
```dart
YTag('小标签', size: YTagSize.small)
YTag('中标签', size: YTagSize.medium)
YTag('大标签', size: YTagSize.large)
```

### 轮廓样式
```dart
YTag('轮廓标签', isOutline: true)
```

## 使用场景

- 状态标记
- 分类标签
- 属性展示
- 关键词标记

## 注意事项

- 轮廓样式为透明背景带边框
- 颜色会根据类型自动匹配
- 支持深色模式自动适配
