# YText & YLink 文本与链接

统一排版的文字与交互式链接。

## YText 参数说明

| 参数 | 类型 | 默认值 | 说明 |
| :--- | :--- | :--- | :--- |
| data | String | - | 文本内容 |
| type | YTextType | YTextType.body | 文本类型 (h1, h2, h3, body, caption) |
| color | Color? | - | 文本颜色 |
| maxLines | int? | - | 最大行数 |

## YLink 参数说明

| 参数 | 类型 | 默认值 | 说明 |
| :--- | :--- | :--- | :--- |
| text | String | - | 链接文字 |
| url | String? | - | 跳转 URL |
| onTap | VoidCallback? | - | 点击回调 |

## 代码演示

```dart
YText('标题内容', type: YTextType.h2)

YLink(
  text: '查看详情',
  onTap: () => print('点击链接'),
)
```
