# YCell 列表单元格

列表项展示组件，常用于设置页面和信息列表。

## 组件说明

YCell 是 Y-Design 的列表单元格组件。提供统一的列表项样式，支持左侧图标、右侧图标、描述文本、备注等配置。YCellGroup 用于将多个 YCell 组合成一组。

## YCell 参数说明

| 参数 | 类型 | 默认值 | 是否必需 | 说明 |
| :--- | :--- | :--- | :--- | :--- |
| title | String | - | 是 | 单元格标题 |
| note | String? | null | 否 | 右侧备注文本 |
| description | String? | null | 否 | 标题下方的描述文本 |
| leftIcon | IconData? | null | 否 | 左侧图标 |
| rightIcon | Widget? | null | 否 | 右侧自定义图标组件 |
| onTap | VoidCallback? | null | 否 | 点击回调 |
| showDivider | bool | true | 否 | 是否显示底部分割线 |
| padding | EdgeInsetsGeometry? | EdgeInsets.all(16) | 否 | 内边距 |

## YCellGroup 参数说明

| 参数 | 类型 | 默认值 | 是否必需 | 说明 |
| :--- | :--- | :--- | :--- | :--- |
| children | List\<Widget\> | - | 是 | 单元格列表 |
| title | String? | null | 否 | 分组标题 |

## 代码示例

### 基础用法
```dart
YCell(
  title: '单元格标题',
)
```

### 带图标
```dart
YCell(
  title: '个人信息',
  leftIcon: Icons.person,
  onTap: () => print('点击了单元格'),
)
```

### 带描述
```dart
YCell(
  title: '用户名',
  description: '这是一段描述文字',
)
```

### 带备注
```dart
YCell(
  title: '手机号',
  note: '138****8888',
)
```

### 可点击单元格
```dart
YCell(
  title: '账号设置',
  leftIcon: Icons.settings,
  onTap: () => Navigator.push(...),
)
```

### 自定义右侧内容
```dart
YCell(
  title: '消息通知',
  rightIcon: Switch(
    value: true,
    onChanged: (value) {},
  ),
)
```

### 单元格组
```dart
YCellGroup(
  title: '基本信息',
  children: [
    YCell(
      title: '姓名',
      note: '张三',
    ),
    YCell(
      title: '年龄',
      note: '25',
    ),
    YCell(
      title: '性别',
      note: '男',
    ),
  ],
)
```

### 设置页面示例
```dart
Column(
  children: [
    YCellGroup(
      title: '账号设置',
      children: [
        YCell(
          title: '修改密码',
          leftIcon: Icons.lock,
          onTap: () {},
        ),
        YCell(
          title: '绑定手机',
          leftIcon: Icons.phone,
          note: '138****8888',
          onTap: () {},
        ),
      ],
    ),
    YCellGroup(
      title: '通用设置',
      children: [
        YCell(
          title: '消息通知',
          leftIcon: Icons.notifications,
          rightIcon: Switch(value: true, onChanged: (v) {}),
        ),
        YCell(
          title: '清除缓存',
          leftIcon: Icons.delete,
          note: '128MB',
          onTap: () {},
        ),
      ],
    ),
  ],
)
```

## 使用场景

- 设置页面
- 个人信息展示
- 功能入口列表
- 表单信息展示

## 注意事项

- 有 onTap 回调时会自动显示右侧箭头图标（除非提供了 rightIcon）
- 分割线默认显示，最后一项通常设置 showDivider: false
- YCellGroup 会自动添加分组标题和背景色
- 支持深色模式自动适配
