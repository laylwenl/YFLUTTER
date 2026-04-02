# YDivider 分割线

分割内容的线性元素。

## 参数说明

| 参数 | 类型 | 默认值 | 说明 |
| :--- | :--- | :--- | :--- |
| text | String? | - | 分割线中间显示的文字 |
| color | Color? | - | 分割线颜色 |
| thickness | double | 0.5 | 分割线厚度 |
| indent | double | 0 | 左侧缩进 |
| endIndent | double | 0 | 右侧缩进 |

## 代码演示

```dart
YDivider()

YDivider(text: '分割文字')
```
---
# YCell 单元格

用于多行、列表式的内容展示。

## 参数说明

| 参数 | 类型 | 默认值 | 说明 |
| :--- | :--- | :--- | :--- |
| title | String | - | 主标题 |
| note | String? | - | 副标题/备注 |
| description | String? | - | 下方详细描述 |
| leftIcon | Widget? | - | 左侧图标或组件 |
| rightIcon | Widget? | - | 右侧图标或组件 |
| onTap | VoidCallback? | - | 点击回调 |
| showArrow | bool | false | 是否显示右侧箭头 |

## 代码演示

```dart
YCell(
  title: '个人资料',
  note: '去完善',
  showArrow: true,
  onTap: () {},
)
```
---
# YCard 卡片

通用的内容层级容器。

## 参数说明

| 参数 | 类型 | 默认值 | 说明 |
| :--- | :--- | :--- | :--- |
| title | String? | - | 卡片标题 |
| extra | Widget? | - | 右上角额外操作区 |
| child | Widget? | - | 主体内容 |
| footer | Widget? | - | 页脚内容 |
| shadow | BoxShadow? | - | 自定义阴影 |

## 代码演示

```dart
YCard(
  title: '今日运动',
  extra: YLink(text: '详情'),
  child: Text('步数: 12,000'),
)
```
---
# YGrid & YLayout 栅格与布局

24 栅格化布局方案。

## YRow 参数说明

| 参数 | 类型 | 默认值 | 说明 |
| :--- | :--- | :--- | :--- |
| children | List<YCol> | - | 栅格列列表 |
| gutter | double | 0 | 栅格间距 |

## YCol 参数说明

| 参数 | 类型 | 默认值 | 说明 |
| :--- | :--- | :--- | :--- |
| span | int | 24 | 占位格数 (共 24 格) |
| offset | int | 0 | 偏移格数 |
| child | Widget? | - | 内容组件 |

## 代码演示

```dart
YRow(
  gutter: 16,
  children: [
    YCol(span: 12, child: Container(color: Colors.blue)),
    YCol(span: 12, child: Container(color: Colors.red)),
  ],
)
```
---
# YAffix 固钉

将内容固定在屏幕指定位置。

## 参数说明

| 参数 | 类型 | 默认值 | 说明 |
| :--- | :--- | :--- | :--- |
| child | Widget | - | 需要固定的组件 |
| offsetTop | double | 0 | 距离顶部偏移量 |

## 代码演示

```dart
YAffix(
  offsetTop: 100,
  child: YButton(text: '固定在顶部'),
)
```
---
# YSectionTitle 区块标题

用于业务模块的分区引导。

## 参数说明

| 参数 | 类型 | 默认值 | 说明 |
| :--- | :--- | :--- | :--- |
| title | String | - | 标题内容 |
| subTitle | String? | - | 副标题内容 |
| showBar | bool | true | 是否显示左侧竖杠 |

## 代码演示

```dart
YSectionTitle(title: '热门专题')
```
