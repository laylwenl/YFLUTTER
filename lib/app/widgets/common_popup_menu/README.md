# CommonPopupMenu 弹出菜单组件

## 功能说明

通用弹出菜单组件，支持自定义菜单项和样式。

## 使用方法

### 基础用法

```dart
import 'package:your_app/app/widgets/common_popup_menu/common_popup_menu.dart';

CommonPopupMenu(
  items: [
    PopupMenuItem(value: 'edit', child: Text('编辑')),
    PopupMenuItem(value: 'delete', child: Text('删除')),
  ],
  onSelected: (value) {
    print('选中: $value');
  },
  child: Icon(Icons.more_vert),
)
```

### 自定义样式

```dart
CommonPopupMenu(
  items: [
    PopupMenuItem(
      value: 'edit',
      child: Row(
        children: [
          Icon(Icons.edit, size: 20),
          SizedBox(width: 8),
          Text('编辑'),
        ],
      ),
    ),
    PopupMenuItem(
      value: 'delete',
      child: Row(
        children: [
          Icon(Icons.delete, size: 20, color: Colors.red),
          SizedBox(width: 8),
          Text('删除', style: TextStyle(color: Colors.red)),
        ],
      ),
    ),
  ],
  onSelected: (value) {
    if (value == 'edit') {
      // 编辑逻辑
    } else if (value == 'delete') {
      // 删除逻辑
    }
  },
  offset: Offset(0, 40),
  child: IconButton(
    icon: Icon(Icons.more_horiz),
    onPressed: null,
  ),
)
```

## 参数说明

| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| items | List<PopupMenuEntry> | 是 | 菜单项列表 |
| onSelected | Function(T)? | 否 | 选中回调 |
| child | Widget? | 否 | 触发按钮 |
| offset | Offset? | 否 | 菜单偏移量 |
| elevation | double? | 否 | 阴影高度 |
| shape | ShapeBorder? | 否 | 菜单形状 |

## 功能特性

- ✅ 灵活的菜单项配置
- ✅ 支持图标和文本
- ✅ 自定义触发按钮
- ✅ 可调整菜单位置
- ✅ 支持自定义样式

## 示例

```dart
// 列表项操作菜单
ListTile(
  title: Text('项目名称'),
  trailing: CommonPopupMenu(
    items: [
      PopupMenuItem(
        value: 'view',
        child: Row(
          children: [
            Icon(Icons.visibility, size: 20),
            SizedBox(width: 8),
            Text('查看'),
          ],
        ),
      ),
      PopupMenuItem(
        value: 'edit',
        child: Row(
          children: [
            Icon(Icons.edit, size: 20),
            SizedBox(width: 8),
            Text('编辑'),
          ],
        ),
      ),
      PopupMenuDivider(),
      PopupMenuItem(
        value: 'delete',
        child: Row(
          children: [
            Icon(Icons.delete, size: 20, color: Colors.red),
            SizedBox(width: 8),
            Text('删除', style: TextStyle(color: Colors.red)),
          ],
        ),
      ),
    ],
    onSelected: (value) {
      switch (value) {
        case 'view':
          // 查看详情
          break;
        case 'edit':
          // 编辑
          break;
        case 'delete':
          // 删除
          break;
      }
    },
    child: Icon(Icons.more_vert),
  ),
)
```
