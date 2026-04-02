# YInput & YTextarea 输入框与文本域

标准的文本输入组件。

## YInput 参数说明

| 参数 | 类型 | 默认值 | 说明 |
| :--- | :--- | :--- | :--- |
| value | String? | - | 当前输入值 |
| placeholder | String | '请输入' | 占位文字 |
| onChanged | ValueChanged<String>? | - | 输入回调 |
| showClear | bool | true | 是否显示清空按钮 |

## YTextarea 参数说明

| 参数 | 类型 | 默认值 | 说明 |
| :--- | :--- | :--- | :--- |
| value | String? | - | 当前输入值 |
| placeholder | String | '请输入' | 占位文字 |
| maxLength | int | 200 | 最大字符长度 |
| showCount | bool | true | 是否显示字数统计 |

## 代码演示

```dart
YInput(placeholder: '请输入用户名', onChanged: (v) => print(v))

YTextarea(placeholder: '请输入备注')
```
---
# YSwitch 开关

二元状态的切换。

## 参数说明

| 参数 | 类型 | 默认值 | 说明 |
| :--- | :--- | :--- | :--- |
| value | bool | false | 开关状态 |
| onChanged | ValueChanged<bool>? | - | 状态改变回调 |

## 代码演示

```dart
YSwitch(value: true, onChanged: (v) => print(v))
```
---
# YSearchBar 搜索框

用于信息检索。

## 参数说明

| 参数 | 类型 | 默认值 | 说明 |
| :--- | :--- | :--- | :--- |
| value | String? | - | 搜索内容 |
| placeholder | String | '搜索' | 占位文字 |
| onChanged | ValueChanged<String>? | - | 实时输入回调 |

## 代码演示

```dart
YSearchBar(placeholder: '搜索美味食物...', onChanged: (v) => print(v))
```
---
# YSlider & YRate 滑块与评分

量化的区间选择。

## YSlider 参数说明

| 参数 | 类型 | 默认值 | 说明 |
| :--- | :--- | :--- | :--- |
| value | double | 0 | 当前值 |
| min | double | 0 | 最小值 |
| max | double | 100 | 最大值 |

## YRate 参数说明

| 参数 | 类型 | 默认值 | 说明 |
| :--- | :--- | :--- | :--- |
| count | int | 5 | 总星数 |
| value | double | 0 | 当前评分 |

## 代码演示

```dart
YSlider(value: 20, min: 0, max: 100)

YRate(value: 4, count: 5)
```
---
# YPicker & YDatePicker 选择器与日期选择器

底部滚轮式数据选择。

## YPicker 参数说明

| 参数 | 类型 | 默认值 | 说明 |
| :--- | :--- | :--- | :--- |
| options | List<String> | - | 数据项列表 |
| onConfirm | ValueChanged<int> | - | 确定回调 |

## YDatePicker 参数说明

| 参数 | 类型 | 默认值 | 说明 |
| :--- | :--- | :--- | :--- |
| initialDate | DateTime? | - | 初始日期 |
| onConfirm | ValueChanged<DateTime> | - | 确定回调 |

## 代码演示

```dart
YPicker.show(context, options: ['选项1', '选项2'], onConfirm: (idx) => print(idx));

YDatePicker.show(context, onConfirm: (date) => print(date));
```
---
# YRadio 单选框

单选列表。

## 参数说明

| 参数 | 类型 | 默认值 | 说明 |
| :--- | :--- | :--- | :--- |
| value | dynamic | - | 本项值 |
| groupValue | dynamic | - | 组当前值 |

## 代码演示

```dart
YRadio(value: 1, groupValue: 1, label: '在线支付')
```
---
# YSelect 下拉选择

轻量级的选项切换。

## 参数说明

| 参数 | 类型 | 默认值 | 说明 |
| :--- | :--- | :--- | :--- |
| options | List<String> | - | 列表内容 |
| onChanged | ValueChanged<String>? | - | 选择回调 |

## 代码演示

```dart
YSelect(options: ['推荐', '最热'], onChanged: (v) {})
```
---
# YTag & YBadge 标签与徽标

分类标记与数字提示。

## YTag 参数说明

| 参数 | 类型 | 默认值 | 说明 |
| :--- | :--- | :--- | :--- |
| text | String | - | 标签文字 |
| type | YAlertType | YAlertType.info | 提示类型 |

## YBadge 参数说明

| 参数 | 类型 | 默认值 | 说明 |
| :--- | :--- | :--- | :--- |
| count | int? | - | 数字 |
| dot | bool | false | 红点 |

## 代码演示

```dart
YTag('热门', type: YAlertType.error)

YBadge(count: 8, child: Icon(Icons.notifications))
```
---
# YListView 增强列表

支持刷新与分页。

## 参数说明

| 参数 | 类型 | 默认值 | 说明 |
| :--- | :--- | :--- | :--- |
| itemsCount | int | - | 总数 |
| itemBuilder | IndexedWidgetBuilder | - | 单项构建 |

## 代码演示

```dart
YListView(itemCount: 20, itemBuilder: (context, index) => ListTile(title: Text('Data $index')))
```
---
# YNetworkImage 网络图片

具备缓存机制的加载容器。

## 参数说明

| 参数 | 类型 | 默认值 | 说明 |
| :--- | :--- | :--- | :--- |
| imageUrl | String | - | URL |
| fit | BoxFit | BoxFit.cover | 填充模式 |

## 代码演示

```dart
YNetworkImage(imageUrl: 'https://example.com/img.jpg')
```
