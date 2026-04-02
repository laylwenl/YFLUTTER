# YBreadcrumb 面包屑

面包屑导航组件。

## 组件说明

YBreadcrumb 是 Y-Design 的面包屑组件。用于显示当前页面在系统层级结构中的位置，并能快速返回上级页面。

## 参数说明

| 参数 | 类型 | 默认值 | 是否必需 | 说明 |
| :--- | :--- | :--- | :--- | :--- |
| items | List\<YBreadcrumbItem\> | - | 是 | 面包屑项列表 |
| separator | String | '/' | 否 | 分隔符 |

## YBreadcrumbItem 参数

| 参数 | 类型 | 默认值 | 是否必需 | 说明 |
| :--- | :--- | :--- | :--- | :--- |
| label | String | - | 是 | 显示文本 |
| onTap | VoidCallback? | null | 否 | 点击回调 |

## 代码示例

### 基础用法
```dart
YBreadcrumb(
  items: [
    YBreadcrumbItem(
      label: '首页',
      onTap: () => Navigator.popUntil(context, (route) => route.isFirst),
    ),
    YBreadcrumbItem(
      label: '商品列表',
      onTap: () => Navigator.pop(context),
    ),
    YBreadcrumbItem(
      label: '商品详情',
    ),
  ],
)
```

### 自定义分隔符
```dart
YBreadcrumb(
  separator: '>',
  items: [
    YBreadcrumbItem(label: '首页', onTap: () {}),
    YBreadcrumbItem(label: '分类', onTap: () {}),
    YBreadcrumbItem(label: '详情'),
  ],
)
```

### 在 AppBar 中使用
```dart
YAppBar(
  title: YBreadcrumb(
    items: [
      YBreadcrumbItem(label: '首页', onTap: () {}),
      YBreadcrumbItem(label: '当前页'),
    ],
  ),
)
```

## 使用场景

- 页面导航
- 层级展示
- 路径指示
- 快速返回

## 注意事项

- 最后一项不可点击，显示为当前页
- 最后一项文字加粗显示
- 其他项显示为主题色，可点击
- 分隔符可自定义
