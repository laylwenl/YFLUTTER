# YTabbar 底部导航栏

页面底部的快速切换菜单。

## 参数说明

| 参数 | 类型 | 默认值 | 说明 |
| :--- | :--- | :--- | :--- |
| items | List<YTabbarItem> | - | 导航项列表 |
| currentIndex | int | 0 | 当前激活项索引 |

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

## 代码演示

```dart
YTabs(tabs: ['全部', '待付款', '待收货'])
```
---
# YDrawer 抽屉

从侧边滑出的临时展示面板。

## 参数说明

| 参数 | 类型 | 默认值 | 说明 |
| :--- | :--- | :--- | :--- |
| title | String? | - | 抽屉标题 |
| child | Widget? | - | 内容区域 |

## 代码演示

```dart
YDrawer.show(context, title: '设置选项', child: Text('抽屉内容'));
```
---
# YSteps 步骤条

流程进度的图形化展示。

## 参数说明

| 参数 | 类型 | 默认值 | 说明 |
| :--- | :--- | :--- | :--- |
| steps | List<String> | - | 步骤描述列表 |
| currentStep | int | 0 | 当前进行到的步数 |

## 代码演示

```dart
YSteps(steps: ['提交', '审核', '完成'], currentStep: 1)
```
---
# YPagination 分页

长列表的翻页控制器。

## 参数说明

| 参数 | 类型 | 默认值 | 说明 |
| :--- | :--- | :--- | :--- |
| total | int | - | 总项数 |
| current | int | 1 | 当前页码 |

## 代码演示

```dart
YPagination(total: 100, current: 2)
```
---
# YToast 轻提示

底层的即时反馈提示。

## 参数说明

| 参数 | 类型 | 默认值 | 说明 |
| :--- | :--- | :--- | :--- |
| message | String | - | 提示文本 |
| icon | IconData? | - | 提示图标 |

## 代码演示

```dart
YToast.show(context, message: '操作成功');
```
---
# YNotification 全局通知

系统级的重要消息提醒。

## 参数说明

| 参数 | 类型 | 默认值 | 说明 |
| :--- | :--- | :--- | :--- |
| message | String | - | 标题内容 |
| description | String? | - | 通知详细描述 |

## 代码演示

```dart
YNotification.show(context, message: '系统通知', description: '您已成功签到');
```
---
# YResult 结果页

操作结束后的反馈展示。

## 参数说明

| 参数 | 类型 | 默认值 | 说明 |
| :--- | :--- | :--- | :--- |
| title | String | - | 标题 |
| subTitle | String? | - | 副标题 |
| status | YAlertType | YAlertType.success | 状态 (success, error, warning, info) |

## 代码演示

```dart
YResult(title: '支付完成', status: YAlertType.success)
```
---
# YFab 悬浮按钮

固定在底部的快速操作入口。

## 参数说明

| 参数 | 类型 | 默认值 | 说明 |
| :--- | :--- | :--- | :--- |
| onPressed | VoidCallback | - | 点击回调 |
| icon | IconData | - | 图标 |

## 代码演示

```dart
YFab(icon: Icons.add, onPressed: () {})
```
