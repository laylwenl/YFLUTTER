# YTag 标签

用于分类、标记和筛选展示。

## 参数说明

| 参数 | 类型 | 默认值 | 说明 |
| :--- | :--- | :--- | :--- |
| text | String | - | 标签文字 |
| type | YAlertType | YAlertType.info | 标签类型 (info, success, warning, error) |
| size | YTagSize | YTagSize.medium | 标签尺寸 (small, medium, large) |
| isOutline | bool | false | 是否为线性描边样式 |

## 代码演示

```dart
YTag('热门', type: YAlertType.error)

YTag('新品', isOutline: true)
```
---
# YBadge 徽标

右上角的数字或红点提示。

## 参数说明

| 参数 | 类型 | 默认值 | 说明 |
| :--- | :--- | :--- | :--- |
| count | int? | - | 显示的数字 |
| dot | bool | false | 是否只显示红点 |
| child | Widget? | - | 被标记的子组件 |
| overflowCount | int | 99 | 超出该数值显示 '+' |

## 代码演示

```dart
YBadge(
  count: 8,
  child: Icon(Icons.notifications),
)

YBadge(dot: true, child: YText('消息'))
```
---
# YAvatar 头像

用于展示用户身份、商家 Logo 或图标。

## 参数说明

| 参数 | 类型 | 默认值 | 说明 |
| :--- | :--- | :--- | :--- |
| url | String? | - | 图片网络地址 |
| text | String? | - | 文字头像内容 |
| icon | IconData? | - | 图标头像内容 |
| size | double | 40 | 头像尺寸 |
| shape | YAvatarShape | YAvatarShape.circle | 头像形状 (circle, square) |

## 代码演示

```dart
YAvatar(url: 'https://example.com/avatar.jpg')

YAvatar(text: '张三', size: 32)
```
---
# YEmptyState 空状态

无内容、网络错误或搜索无结果时的占位提示。

## 参数说明

| 参数 | 类型 | 默认值 | 说明 |
| :--- | :--- | :--- | :--- |
| title | String | '暂无数据' | 提示标题 |
| description | String? | - | 详细描述文本 |
| image | Widget? | - | 自定义插图组件 |
| action | Widget? | - | 底部操作按钮组件 |

## 代码演示

```dart
YEmptyState(
  title: '搜索无结果',
  description: '换个关键词试试吧',
  action: YButton(text: '重新搜索', onPressed: () {}),
)
```
---
# YListView 增强列表

支持下拉刷新和上拉加载更多的滚动列表。

## 参数说明

| 参数 | 类型 | 默认值 | 说明 |
| :--- | :--- | :--- | :--- |
| itemCount | int | - | 数据总项数 |
| itemBuilder | IndexedWidgetBuilder | - | 单项构建回调 |
| onRefresh | RefreshCallback | - | 下拉刷新回调 |
| onLoadMore | VoidCallback | - | 加载更多回调 |
| isLoading | bool | false | 是否加载中 |
| hasMore | bool | true | 是否还有更多数据 |
| isEmpty | bool | false | 是否展示空状态 |

## 代码演示

```dart
YListView(
  itemCount: 20,
  onRefresh: () async {},
  itemBuilder: (context, index) => ListTile(title: Text('Item $index')),
)
```
---
# YImagePreview & YGalleryPreview 图片与相册预览

全屏大图交互体验。

## YImagePreview 参数说明

| 参数 | 类型 | 默认值 | 说明 |
| :--- | :--- | :--- | :--- |
| imageUrl | String | - | 要查看的图片地址 |

## 代码演示

```dart
YImagePreview.show(context, imageUrl: 'https://example.com/big.jpg');
```
---
# YNetworkImage 网络图片

具备缓存与占位机制的图片加载容器。

## 参数说明

| 参数 | 类型 | 默认值 | 说明 |
| :--- | :--- | :--- | :--- |
| imageUrl | String | - | 图片网络地址 |
| width | double? | - | 宽度 |
| height | double? | - | 高度 |
| fit | BoxFit | BoxFit.cover | 填充模式 |

## 代码演示

```dart
YNetworkImage(
  imageUrl: 'https://images.unsplash.com/photo-1504674900247-0877df9cc836?w=200',
  width: 100,
  height: 100,
)
```
