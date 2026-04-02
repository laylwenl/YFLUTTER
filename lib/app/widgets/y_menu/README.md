# YMenu 菜单

下拉菜单组件。

## 组件说明

YMenu 是 Y-Design 的菜单组件。基于 PopupMenuButton 实现样式统一的下拉菜单，支持图标、禁用项、危险操作和分割线。

## 参数说明

| 参数 | 类型 | 默认值 | 是否必需 | 说明 |
| :--- | :--- | :--- | :--- | :--- |
| items | List\<YMenuItem\> | - | 是 | 菜单项列表 |
| child | Widget | - | 是 | 触发菜单的子组件（如按钮、图标） |
| onSelected | ValueChanged\<String\>? | null | 否 | 选中菜单项时的回调，返回菜单项的 value |
| placement | YMenuPlacement | YMenuPlacement.bottomRight | 否 | 菜单弹出位置 |

## 枚举类型

### YMenuPlacement
- `bottomLeft` - 左下方弹出
- `bottomRight` - 右下方弹出
- `topRight` - 右上方弹出

### YMenuItem 参数

| 参数 | 类型 | 默认值 | 是否必需 | 说明 |
| :--- | :--- | :--- | :--- | :--- |
| value | String | - | 是 | 唯一标识符（也是 onSelected 的回调值） |
| label | String | - | 是 | 显示文本 |
| icon | IconData? | null | 否 | 菜单项图标 |
| isDisabled | bool | false | 否 | 是否禁用 |
| isDanger | bool | false | 否 | 是否为危险操作（显示红色） |
| isDivider | bool | false | 否 | 是否为分割线（为 true 时其他属性无效） |

## 代码示例

### 基础用法
```dart
YMenu(
  items: [
    YMenuItem(value: 'edit', label: '编辑'),
    YMenuItem(value: 'delete', label: '删除'),
  ],
  onSelected: (value) {
    print('选中了：$value');
  },
  child: IconButton(
    icon: Icon(Icons.more_vert),
    onPressed: () {},
  ),
)
```

### 带图标
```dart
YMenu(
  items: [
    YMenuItem(
      value: 'edit',
      label: '编辑',
      icon: Icons.edit,
    ),
    YMenuItem(
      value: 'share',
      label: '分享',
      icon: Icons.share,
    ),
    YMenuItem(
      value: 'delete',
      label: '删除',
      icon: Icons.delete,
      isDanger: true,
    ),
  ],
  onSelected: (value) {},
  child: Icon(Icons.more_horiz),
)
```

### 带分割线
```dart
YMenu(
  items: [
    YMenuItem(value: 'view', label: '查看'),
    YMenuItem(value: 'edit', label: '编辑'),
    YMenuItem(value: 'divider', label: '', isDivider: true),
    YMenuItem(value: 'delete', label: '删除', isDanger: true),
  ],
  onSelected: (value) {},
  child: Icon(Icons.more_vert),
)
```

### 禁用菜单项
```dart
YMenu(
  items: [
    YMenuItem(value: 'edit', label: '编辑'),
    YMenuItem(
      value: 'delete',
      label: '删除',
      isDisabled: true,
    ),
  ],
  onSelected: (value) {},
  child: Icon(Icons.more_vert),
)
```

### 不同弹出位置
```dart
// 左下方弹出
YMenu(
  placement: YMenuPlacement.bottomLeft,
  items: [...],
  child: Icon(Icons.more_vert),
)

// 右上方弹出
YMenu(
  placement: YMenuPlacement.topRight,
  items: [...],
  child: Icon(Icons.more_vert),
)
```

### 列表项操作菜单
```dart
ListTile(
  title: Text('列表项'),
  trailing: YMenu(
    items: [
      YMenuItem(value: 'edit', label: '编辑', icon: Icons.edit),
      YMenuItem(value: 'delete', label: '删除', icon: Icons.delete, isDanger: true),
    ],
    onSelected: (value) {
      if (value == 'edit') {
        // 编辑操作
      } else if (value == 'delete') {
        // 删除操作
      }
    },
    child: Icon(Icons.more_vert),
  ),
)
```

## 使用场景

- 列表项操作菜单
- 更多操作入口
- 右键菜单
- 工具栏下拉菜单

## 注意事项

- 点击 child 组件会触发菜单弹出
- 危险操作（isDanger: true）会以红色显示
- 禁用的菜单项不可点击且显示为灰色
- 分割线项（isDivider: true）只显示分割线，其他属性无效
- 支持深色模式自动适配
