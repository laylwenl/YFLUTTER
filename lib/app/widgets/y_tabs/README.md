# YTabs 标签页

标签页切换组件。

## 组件说明

YTabs 是 Y-Design 的标签页组件。支持平滑切换与多种样式，用于内容分类展示。

## 参数说明

| 参数 | 类型 | 默认值 | 是否必需 | 说明 |
| :--- | :--- | :--- | :--- | :--- |
| tabs | List<String> | - | 是 | 标签文字列表 |
| children | List<Widget> | - | 是 | 标签页内容列表 |
| currentIndex | int | 0 | 否 | 当前选中索引 |
| onTap | ValueChanged<int>? | null | 否 | 标签点击回调 |
| isScrollable | bool | false | 否 | 标签是否可滚动 |

## 代码示例

### 基础用法
```dart
YTabs(
  tabs: ['推荐', '关注', '热门'],
  children: [
    Center(child: Text('推荐内容')),
    Center(child: Text('关注内容')),
    Center(child: Text('热门内容')),
  ],
)
```

### 可滚动标签
```dart
YTabs(
  tabs: ['标签1', '标签2', '标签3', '标签4', '标签5'],
  isScrollable: true,
  children: [
    // 对应的内容页面
  ],
)
```

### 监听切换
```dart
YTabs(
  tabs: ['全部', '待付款', '待发货', '已完成'],
  currentIndex: selectedIndex,
  onTap: (index) {
    setState(() {
      selectedIndex = index;
    });
    // 加载对应数据
  },
  children: [
    // 对应的内容页面
  ],
)
```

## 使用场景

- 内容分类展示
- 订单状态切换
- 新闻频道切换
- 设置分组

## 注意事项

- tabs 和 children 数量必须一致
- 标签过多时建议使用 isScrollable
- 支持深色模式自动适配
