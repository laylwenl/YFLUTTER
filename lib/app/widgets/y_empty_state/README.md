# YEmptyState 空状态

空数据或错误状态的占位展示组件。

## 组件说明

YEmptyState 是 Y-Design 的空状态组件。用于展示无数据或错误后的占位图，提供友好的视觉反馈和操作引导。

## 参数说明

| 参数 | 类型 | 默认值 | 是否必需 | 说明 |
| :--- | :--- | :--- | :--- | :--- |
| title | String | '暂无数据' | 否 | 标题文字 |
| description | String? | null | 否 | 描述文字 |
| image | Widget? | null | 否 | 自定义图片或图标 |
| action | Widget? | null | 否 | 操作按钮 |

## 代码示例

### 基础用法
```dart
YEmptyState()
```

### 自定义标题
```dart
YEmptyState(
  title: '暂无订单',
)
```

### 带描述
```dart
YEmptyState(
  title: '暂无数据',
  description: '当前没有任何内容，请稍后再试',
)
```

### 带操作按钮
```dart
YEmptyState(
  title: '加载失败',
  description: '网络连接失败，请重试',
  action: YButton(
    text: '重新加载',
    onPressed: () {
      _loadData();
    },
  ),
)
```

### 自定义图标
```dart
YEmptyState(
  title: '购物车是空的',
  description: '快去添加商品吧',
  image: Icon(
    Icons.shopping_cart_outlined,
    size: 80,
    color: Colors.grey,
  ),
  action: YButton(
    text: '去购物',
    onPressed: () {},
  ),
)
```

## 使用场景

- 列表无数据
- 搜索无结果
- 网络请求失败
- 页面加载错误

## 注意事项

- 默认垂直居中显示
- 图片优先级高于默认图标
- 按钮为空时不显示操作区域
- 支持深色模式自动适配
