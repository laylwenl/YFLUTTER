# YAppBar 导航栏

顶部固定的系统导航条。

## 参数说明

| 参数 | 类型 | 默认值 | 说明 |
| :--- | :--- | :--- | :--- |
| title | String | - | 导航栏标题 |
| showLeading | bool | false | 是否显示返回按钮 |
| actions | List<Widget>? | - | 右侧操作区 |
| backgroundColor | Color? | - | 导航栏背景色 |
| centerTitle | bool | true | 标题是否居中 |

## 代码演示

```dart
YAppBar(
  title: '今日美味',
  showLeading: true,
  actions: [
    YIcon(Icons.share_rounded),
  ],
)
```
---
# YTabbar 底部导航栏

页面底部的快速切换菜单。

## 参数说明

| 参数 | 类型 | 默认值 | 说明 |
| :--- | :--- | :--- | :--- |
| items | List<YTabbarItem> | - | 导航项列表 |
| currentIndex | int | 0 | 当前激活项索引 |
| onTap | ValueChanged<int>? | - | 切换回调 |

## 代码演示

```dart
YTabbar(
  items: [
    YTabbarItem(icon: Icons.home, label: '首页'),
    YTabbarItem(icon: Icons.person, label: '我的'),
  ],
)
```
---
# YTabs 标签页

支持滑动切换的顶部标签。

## 参数说明

| 参数 | 类型 | 默认值 | 说明 |
| :--- | :--- | :--- | :--- |
| tabs | List<String> | - | 标签文字列表 |
| activeIndex | int | 0 | 当前索引 |
| onChanged | ValueChanged<int>? | - | 切换回调 |

## 代码演示

```dart
YTabs(
  tabs: ['全部', '待付款', '待收货'],
  onChanged: (index) => print(index),
)
```
---
# YSteps & YBreadcrumb 步骤条与面包屑

标识進度或层级的引导组件。

## YSteps 参数说明

| 参数 | 类型 | 默认值 | 说明 |
| :--- | :--- | :--- | :--- |
| steps | List<String> | - | 步骤名称列表 |
| currentStep | int | 0 | 当前完成步数 |

## YBreadcrumb 参数说明

| 参数 | 类型 | 默认值 | 说明 |
| :--- | :--- | :--- | :--- |
| items | List<String> | - | 层级路径列表 |

## 代码演示

```dart
YSteps(
  steps: ['提交订单', '支付成功', '已发货'],
  currentStep: 1,
)
```
---
# YPagination 分页

长列表的翻页控制器。

## 参数说明

| 参数 | 类型 | 默认值 | 说明 |
| :--- | :--- | :--- | :--- |
| total | int | - | 总项数 |
| current | int | 1 | 当前页码 |
| pageSize | int | 10 | 每页项数 |
| onChange | ValueChanged<int>? | - | 翻页回调 |

## 代码演示

```dart
YPagination(total: 100, current: 2)
```
---
# YBacktop & YMenu 回到顶部与菜单

快捷操作入口。

## YMenu 参数说明

| 参数 | 类型 | 默认值 | 说明 |
| :--- | :--- | :--- | :--- |
| options | List<String> | - | 选项列表 |
| onSelected | ValueChanged<int>? | - | 选择回调 |

## 代码演示

```dart
YMenu(options: ['编辑', '删除'])
```
