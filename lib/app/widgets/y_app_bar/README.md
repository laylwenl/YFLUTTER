# YAppBar 导航栏

顶部导航栏组件。

## 组件说明

YAppBar 是 Y-Design 的导航栏组件。支持沉浸式、大标题与多种动作，提供统一的页面顶部导航样式。

## 参数说明

| 参数 | 类型 | 默认值 | 是否必需 | 说明 |
| :--- | :--- | :--- | :--- | :--- |
| title | String | - | 是 | 导航栏标题 |
| showLeading | bool | true | 否 | 是否显示左侧返回按钮 |
| leading | Widget? | null | 否 | 自定义左侧组件 |
| actions | List\<Widget\>? | null | 否 | 右侧操作按钮列表 |
| backgroundColor | Color? | null | 否 | 背景颜色，未指定则使用主题色 |
| centerTitle | bool | true | 否 | 标题是否居中 |
| bottom | PreferredSizeWidget? | null | 否 | 底部组件（如 TabBar） |
| elevation | double | 0 | 否 | 阴影高度 |
| onLeadingPressed | VoidCallback? | null | 否 | 左侧按钮点击回调 |
| glassEffect | bool | false | 否 | 是否启用毛玻璃效果（暂未实现） |

## 代码示例

### 基础用法
```dart
Scaffold(
  appBar: YAppBar(
    title: '页面标题',
  ),
  body: YourContent(),
)
```

### 带右侧操作
```dart
YAppBar(
  title: '消息',
  actions: [
    IconButton(
      icon: Icon(Icons.search),
      onPressed: () {},
    ),
    IconButton(
      icon: Icon(Icons.more_vert),
      onPressed: () {},
    ),
  ],
)
```

### 自定义左侧按钮
```dart
YAppBar(
  title: '设置',
  leading: IconButton(
    icon: Icon(Icons.menu),
    onPressed: () {
      Scaffold.of(context).openDrawer();
    },
  ),
)
```

### 不显示返回按钮
```dart
YAppBar(
  title: '首页',
  showLeading: false,
)
```

### 自定义返回逻辑
```dart
YAppBar(
  title: '编辑',
  onLeadingPressed: () {
    // 自定义返回逻辑
    showDialog(...);
  },
)
```

### 配合 TabBar 使用
```dart
YAppBar(
  title: '分类',
  bottom: TabBar(
    tabs: [
      Tab(text: '推荐'),
      Tab(text: '热门'),
      Tab(text: '最新'),
    ],
  ),
)
```

### 标题左对齐
```dart
YAppBar(
  title: '我的',
  centerTitle: false,
)
```

## 使用场景

- 页面顶部导航
- 标题展示
- 返回上一页
- 页面操作入口

## 注意事项

- 默认显示返回按钮，点击会调用 Navigator.pop
- 标题默认居中显示
- 默认无阴影（elevation: 0）
- 支持深色模式自动适配
- 实现了 PreferredSizeWidget 接口，可直接用于 Scaffold.appBar
