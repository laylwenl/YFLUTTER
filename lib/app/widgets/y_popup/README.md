# YPopup 弹出层

弹出层容器组件。

## 组件说明

YPopup 是 Y-Design 的弹出层组件。用于从屏幕边缘弹出的浮层，支持上下左右和居中五个位置。

## 静态方法

### YPopup.show - 显示弹出层

**参数说明：**

| 参数 | 类型 | 默认值 | 是否必需 | 说明 |
| :--- | :--- | :--- | :--- | :--- |
| context | BuildContext | - | 是 | 上下文 |
| child | Widget | - | 是 | 弹出层内容 |
| position | YPopupPosition | YPopupPosition.bottom | 否 | 弹出位置 |
| barrierDismissible | bool | true | 否 | 点击遮罩是否关闭 |
| barrierColor | Color? | null | 否 | 遮罩颜色 |

## 枚举类型

### YPopupPosition
- `top` - 从顶部弹出
- `bottom` - 从底部弹出
- `left` - 从左侧弹出
- `right` - 从右侧弹出
- `center` - 居中弹出

## 代码示例

### 从底部弹出
```dart
YPopup.show(
  context,
  child: Container(
    padding: EdgeInsets.all(20),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('弹出层内容'),
        SizedBox(height: 16),
        YButton(
          text: '确定',
          onPressed: () => Navigator.pop(context),
        ),
      ],
    ),
  ),
)
```

### 从顶部弹出
```dart
YPopup.show(
  context,
  position: YPopupPosition.top,
  child: Container(
    padding: EdgeInsets.all(20),
    child: Text('顶部通知'),
  ),
)
```

### 居中弹出
```dart
YPopup.show(
  context,
  position: YPopupPosition.center,
  child: Container(
    width: 300,
    padding: EdgeInsets.all(24),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('提示', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        SizedBox(height: 16),
        Text('这是一个居中弹出的提示框'),
      ],
    ),
  ),
)
```

### 禁止点击遮罩关闭
```dart
YPopup.show(
  context,
  barrierDismissible: false,
  child: Container(
    padding: EdgeInsets.all(20),
    child: Text('必须点击按钮才能关闭'),
  ),
)
```

## 使用场景

- 操作菜单
- 选择器
- 信息展示
- 自定义弹窗

## 注意事项

- 返回值为 Future，可以接收关闭时传递的数据
- 不同位置的弹出层有不同的圆角样式
- 支持深色模式自动适配
