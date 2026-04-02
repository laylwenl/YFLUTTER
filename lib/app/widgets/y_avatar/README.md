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

## 代码演示

```dart
YCard(
  title: '今日运动',
  extra: YLink(text: '详情'),
  child: Text('步数: 12,000'),
)
```
---
# YEmptyState 空状态

无内容或错误时的占位提示。

## 参数说明

| 参数 | 类型 | 默认值 | 说明 |
| :--- | :--- | :--- | :--- |
| title | String | '暂无数据' | 提示标题 |
| description | String? | - | 详细描述文本 |
| action | Widget? | - | 底部操作按钮组件 |

## 代码演示

```dart
YEmptyState(
  title: '搜索无结果',
  action: YButton(text: '重新搜索', onPressed: () {}),
)
```
---
# YLoading 加载

全屏或局部加载状态展示。

## 参数说明

| 参数 | 类型 | 默认值 | 说明 |
| :--- | :--- | :--- | :--- |
| text | String? | - | 加载提示语 |
| size | double | 24 | 动画大小 |
| color | Color | Primary | 动画颜色 |

## 代码演示

```dart
YLoading.show(context, text: '提交中...');
```
---
# YInputNumber 数字输入

用于数值等级或数量的精确调节。

## 参数说明

| 参数 | 类型 | 默认值 | 说明 |
| :--- | :--- | :--- | :--- |
| value | num | - | 当前数值 |
| min | num? | - | 最小值 |
| max | num? | - | 最大值 |

## 代码演示

```dart
YInputNumber(value: 1, min: 1, max: 10)
```
---
# YCheckbox 复选框

选项的勾选交互。

## 参数说明

| 参数 | 类型 | 默认值 | 说明 |
| :--- | :--- | :--- | :--- |
| value | bool | false | 选中状态 |
| label | String? | - | 文字说明 |

## 代码演示

```dart
YCheckbox(value: true, label: '同意条款')
```
---
# YDivider 分割线

分割内容的线性元素。

## 参数说明

| 参数 | 类型 | 默认值 | 说明 |
| :--- | :--- | :--- | :--- |
| text | String? | - | 中间文字 |

## 代码演示

```dart
YDivider(text: '分割线内容')
```
