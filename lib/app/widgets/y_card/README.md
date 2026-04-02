# YCard 卡片

通用卡片容器组件。

## 组件说明

YCard 是 Y-Design 的卡片组件。提供统一的卡片容器样式，支持标题、额外操作、边框、阴影等配置。适用于信息分组展示、内容模块化布局等场景。

## 参数说明

| 参数 | 类型 | 默认值 | 是否必需 | 说明 |
| :--- | :--- | :--- | :--- | :--- |
| child | Widget | - | 是 | 卡片内容 |
| title | String? | null | 否 | 卡片标题 |
| extra | Widget? | null | 否 | 标题栏右侧的额外内容 |
| padding | EdgeInsetsGeometry? | EdgeInsets.all(16) | 否 | 内容区域内边距 |
| margin | EdgeInsetsGeometry? | null | 否 | 卡片外边距 |
| radius | double? | 8.0 | 否 | 卡片圆角半径 |
| showBorder | bool | true | 否 | 是否显示边框 |
| shadow | bool | false | 否 | 是否显示阴影 |
| onTap | VoidCallback? | null | 否 | 点击卡片的回调 |
| footer | Widget? | null | 否 | 卡片底部内容 |

## 代码示例

### 基础用法
```dart
YCard(
  child: Text('这是卡片内容'),
)
```

### 带标题
```dart
YCard(
  title: '卡片标题',
  child: Text('这是卡片内容'),
)
```

### 带标题和额外操作
```dart
YCard(
  title: '用户信息',
  extra: TextButton(
    onPressed: () {},
    child: Text('编辑'),
  ),
  child: Column(
    children: [
      Text('姓名：张三'),
      Text('年龄：25'),
    ],
  ),
)
```

### 可点击卡片
```dart
YCard(
  title: '点击查看详情',
  onTap: () => print('卡片被点击'),
  child: Text('这是卡片内容'),
)
```

### 带阴影
```dart
YCard(
  shadow: true,
  child: Text('带阴影的卡片'),
)
```

### 无边框
```dart
YCard(
  showBorder: false,
  child: Text('无边框卡片'),
)
```

## 使用场景

- 信息分组展示
- 列表项容器
- 表单区域划分
- 内容模块化布局

## 注意事项

- 标题和 extra 会显示在顶部，并用分割线与内容区分隔
- footer 会显示在底部，并用分割线与内容区分隔
- 点击事件会应用到整个卡片区域
- 阴影效果适合用于需要突出显示的卡片
