# YCard 卡片

通用的内容层级容器，支持标题、附加操作位和页脚。

## 参数说明

| 参数 | 类型 | 默认值 | 说明 |
| :--- | :--- | :--- | :--- |
| child | Widget | - | 卡片主体内容 |
| title | String? | - | 卡片标题 |
| extra | Widget? | - | 右上角额外操作区 (如链接、按钮) |
| footer | Widget? | - | 卡片底部操作区 |
| padding | EdgeInsetsGeometry? | 16 | 内边距 |
| margin | EdgeInsetsGeometry? | - | 外边距 |
| radius | double? | 12 | 圆角半径 |
| showBorder | bool | true | 是否显示边框 |
| shadow | bool | false | 是否显示阴影 |
| onTap | VoidCallback? | - | 点击回调 |

## 代码演示

### 基础用法
```dart
YCard(
  title: '今日运动',
  child: Text('步数: 12,000'),
)
```

### 带操作位的卡片
```dart
YCard(
  title: '收件地址',
  extra: YLink(text: '修改'),
  child: Text('广东省深圳市南山区软件产业基地 A 栋 602'),
)
```

### 带页脚的卡片
```dart
YCard(
  title: '待支付订单',
  child: Text('订单编号: YF20260401\n总金额: ¥299.00'),
  footer: Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    alignment: Alignment.centerRight,
    child: YButton(text: '立即支付', size: YButtonSize.small, onPressed: () {}),
  ),
)
```
