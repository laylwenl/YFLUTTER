# YPopupMenu 弹出菜单组件

## 功能说明

`YPopupMenu` 是一个高度可定制的弹出选单组件，基于 Flutter 原生 `PopupMenuButton` 封装，支持自定义触发器、菜单项内容及布局偏移。

## 功能特性

- ✅ **灵活触发**：支持任何 Widget 作为菜单触发器（child）。
- ✅ **丰富项配置**：支持图标、文本、分割线等多种菜单项组合。
- ✅ **位置微调**：支持通过 `offset` 参数精确控制菜单弹出位置。
- ✅ **样式统一**：阴影、圆角、背景色自动适配 YFlutter 全局主题。
- ✅ **类型安全**：支持泛型 T 以确保选中值处理的类型安全。

## 使用方法

### 基础用法

```dart
import 'package:y_flutter/app/widgets/y_popup_menu/y_popup_menu.dart';

YPopupMenu<String>(
  items: [
    const PopupMenuItem(value: 'edit', child: Text('编辑')),
    const PopupMenuItem(value: 'delete', child: Text('删除')),
  ],
  onSelected: (value) {
    print('选中操作: $value');
  },
  child: const Icon(Icons.more_vert),
)
```

### 自定义图标菜单

```dart
YPopupMenu<String>(
  items: [
     PopupMenuItem(
      value: 'share',
      child: Row(
        children: const [
          Icon(Icons.share, size: 18),
          SizedBox(width: 8),
          Text('分享'),
        ],
      ),
    ),
  ],
  offset: const Offset(0, 40),
  onSelected: (value) => handleShare(),
  child: const YButton(text: '更多操作', type: YButtonType.outline),
)
```

## 参数说明

| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| items | List<PopupMenuEntry<T>> | 是 | 菜单项列表 |
| onSelected | Function(T)? | 否 | 选中某项时的回调函数 |
| child | Widget? | 否 | 触发菜单的组件 |
| offset | Offset | 否 | 菜单相对于触发组件的偏移量 |
| shape | ShapeBorder? | 否 | 菜单弹窗的形状（默认带圆角） |

## 最佳实践

- 对于列表项操作，建议将 `YPopupMenu` 放置在 `ListTile` 的 `trailing` 属性中。
- 建议为 `items` 中的重要操作（如删除）使用不同的文字颜色以示区分。
- 偏移量 `offset` 通常用于避免菜单遮挡触发图标。
