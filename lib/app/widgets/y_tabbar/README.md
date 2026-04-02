# YTabbar 底部标签栏

底部导航标签栏组件。

## 组件说明

YTabbar 是 Y-Design 的底部标签栏组件。用于应用主导航，支持图标和文字，提供选中状态的视觉反馈。

## 参数说明

| 参数 | 类型 | 默认值 | 是否必需 | 说明 |
| :--- | :--- | :--- | :--- | :--- |
| currentIndex | int | - | 是 | 当前选中的索引 |
| items | List\<YTabbarItem\> | - | 是 | 标签项列表 |
| onTap | ValueChanged\<int\>? | null | 否 | 点击标签的回调 |
| backgroundColor | Color? | null | 否 | 背景颜色 |

## YTabbarItem 参数

| 参数 | 类型 | 默认值 | 是否必需 | 说明 |
| :--- | :--- | :--- | :--- | :--- |
| icon | IconData | - | 是 | 未选中时的图标 |
| activeIcon | IconData? | null | 否 | 选中时的图标 |
| label | String | - | 是 | 标签文字 |

## 代码示例

### 基础用法
```dart
class HomePage extends StatefulWidget {
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _buildBody(),
      bottomNavigationBar: YTabbar(
        currentIndex: currentIndex,
        items: [
          YTabbarItem(
            icon: Icons.home_outlined,
            activeIcon: Icons.home,
            label: '首页',
          ),
          YTabbarItem(
            icon: Icons.category_outlined,
            activeIcon: Icons.category,
            label: '分类',
          ),
          YTabbarItem(
            icon: Icons.shopping_cart_outlined,
            activeIcon: Icons.shopping_cart,
            label: '购物车',
          ),
          YTabbarItem(
            icon: Icons.person_outline,
            activeIcon: Icons.person,
            label: '我的',
          ),
        ],
        onTap: (index) {
          setState(() => currentIndex = index);
        },
      ),
    );
  }

  Widget _buildBody() {
    switch (currentIndex) {
      case 0:
        return HomeTab();
      case 1:
        return CategoryTab();
      case 2:
        return CartTab();
      case 3:
        return ProfileTab();
      default:
        return HomeTab();
    }
  }
}
```

### 自定义背景色
```dart
YTabbar(
  currentIndex: 0,
  backgroundColor: Colors.white,
  items: [...],
  onTap: (index) {},
)
```

## 使用场景

- 应用主导航
- 多页面切换
- 功能模块入口

## 注意事项

- 通常放置在 Scaffold 的 bottomNavigationBar 属性
- 选中项会高亮显示为主题色
- 未选中项显示为灰色
- 建议标签数量为 3-5 个
- 支持深色模式自动适配
