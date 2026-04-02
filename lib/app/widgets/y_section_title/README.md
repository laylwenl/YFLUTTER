# YSectionTitle 区块标题

区块标题组件。

## 组件说明

YSectionTitle 是 Y-Design 的区块标题组件。用于标识内容区块，支持左侧标记线、副标题和右侧额外内容。

## 参数说明

| 参数 | 类型 | 默认值 | 是否必需 | 说明 |
| :--- | :--- | :--- | :--- | :--- |
| title | String | - | 是 | 标题文字 |
| subTitle | String? | null | 否 | 副标题文字 |
| extra | Widget? | null | 否 | 右侧额外内容 |
| showMarker | bool | true | 否 | 是否显示左侧标记线 |

## 代码示例

### 基础用法
```dart
YSectionTitle(title: '基本信息')
```

### 带副标题
```dart
YSectionTitle(
  title: '订单列表',
  subTitle: '共 10 条',
)
```

### 带右侧操作
```dart
YSectionTitle(
  title: '推荐商品',
  extra: TextButton(
    onPressed: () {},
    child: Text('查看更多'),
  ),
)
```

### 不显示标记线
```dart
YSectionTitle(
  title: '标题',
  showMarker: false,
)
```

## 使用场景

- 内容区块标题
- 列表分组标题
- 表单分组标题
- 页面区域划分

## 注意事项

- 左侧标记线为主题色
- 标题字体大小为 16px，加粗显示
- 副标题字体大小为 12px，灰色显示
- 支持深色模式自动适配
