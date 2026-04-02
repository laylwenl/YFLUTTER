# YDrawer 侧边抽屉

侧边滑出的抽屉面板组件。

## 组件说明

YDrawer 是 Y-Design 的侧边抽屉组件。用于承载复杂的内容或导航菜单，从屏幕侧边滑出。支持自定义标题和宽度。

## 参数说明

| 参数 | 类型 | 默认值 | 是否必需 | 说明 |
| :--- | :--- | :--- | :--- | :--- |
| child | Widget | - | 是 | 抽屉内容 |
| title | String? | null | 否 | 抽屉标题 |
| width | double | 280 | 否 | 抽屉宽度 |

## 代码示例

### 基础用法
```dart
Scaffold(
  drawer: YDrawer(
    child: ListView(
      children: [
        ListTile(title: Text('菜单项 1')),
        ListTile(title: Text('菜单项 2')),
      ],
    ),
  ),
  appBar: AppBar(
    title: Text('页面标题'),
  ),
  body: Center(child: Text('页面内容')),
)
```

### 带标题
```dart
YDrawer(
  title: '导航菜单',
  child: ListView(
    children: [
      ListTile(
        leading: Icon(Icons.home),
        title: Text('首页'),
        onTap: () {},
      ),
      ListTile(
        leading: Icon(Icons.settings),
        title: Text('设置'),
        onTap: () {},
      ),
    ],
  ),
)
```

### 自定义宽度
```dart
YDrawer(
  width: 320,
  title: '侧边栏',
  child: YourCustomContent(),
)
```

### 使用 YCell 构建菜单
```dart
YDrawer(
  title: '功能菜单',
  child: Column(
    children: [
      YCell(
        title: '个人中心',
        leftIcon: Icons.person,
        onTap: () {
          Navigator.pop(context);
          // 跳转到个人中心
        },
      ),
      YCell(
        title: '我的订单',
        leftIcon: Icons.shopping_bag,
        onTap: () {},
      ),
      YCell(
        title: '设置',
        leftIcon: Icons.settings,
        onTap: () {},
      ),
    ],
  ),
)
```

### 右侧抽屉
```dart
Scaffold(
  endDrawer: YDrawer(
    title: '筛选',
    child: YourFilterContent(),
  ),
  body: YourContent(),
)
```

## 使用场景

- 应用导航菜单
- 筛选面板
- 设置面板
- 用户信息侧边栏

## 注意事项

- 需要配合 Scaffold 的 drawer 或 endDrawer 属性使用
- drawer 从左侧滑出，endDrawer 从右侧滑出
- 点击遮罩层或滑动可关闭抽屉
- 标题会显示在顶部并用分割线与内容区分隔
- 支持深色模式自动适配
