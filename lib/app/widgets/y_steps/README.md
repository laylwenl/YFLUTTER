# YSteps 步骤条

流程步骤展示组件。

## 组件说明

YSteps 是 Y-Design 的步骤条组件。用于展示复杂流程的任务进度，支持横向和纵向两种布局。

## 参数说明

| 参数 | 类型 | 默认值 | 是否必需 | 说明 |
| :--- | :--- | :--- | :--- | :--- |
| current | int | - | 是 | 当前进度（从 0 开始） |
| steps | List\<YStepItem\> | - | 是 | 步骤项列表 |
| direction | Axis | Axis.horizontal | 否 | 排列方向：horizontal(横向)、vertical(纵向) |

## YStepItem 参数

| 参数 | 类型 | 默认值 | 是否必需 | 说明 |
| :--- | :--- | :--- | :--- | :--- |
| title | String | - | 是 | 步骤标题 |
| description | String? | null | 否 | 步骤描述（仅纵向布局显示） |

## 代码示例

### 基础用法
```dart
YSteps(
  current: 1,
  steps: [
    YStepItem(title: '步骤一'),
    YStepItem(title: '步骤二'),
    YStepItem(title: '步骤三'),
  ],
)
```

### 纵向布局
```dart
YSteps(
  current: 1,
  direction: Axis.vertical,
  steps: [
    YStepItem(
      title: '提交订单',
      description: '2024-01-15 10:30',
    ),
    YStepItem(
      title: '商家接单',
      description: '2024-01-15 10:35',
    ),
    YStepItem(
      title: '配送中',
      description: '预计 30 分钟送达',
    ),
    YStepItem(
      title: '已完成',
    ),
  ],
)
```

### 订单流程示例
```dart
class OrderProgress extends StatefulWidget {
  @override
  State<OrderProgress> createState() => _OrderProgressState();
}

class _OrderProgressState extends State<OrderProgress> {
  int currentStep = 0;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        YSteps(
          current: currentStep,
          steps: [
            YStepItem(title: '下单'),
            YStepItem(title: '支付'),
            YStepItem(title: '发货'),
            YStepItem(title: '完成'),
          ],
        ),
        SizedBox(height: 24),
        YButton(
          text: '下一步',
          onPressed: currentStep < 3
              ? () => setState(() => currentStep++)
              : null,
        ),
      ],
    );
  }
}
```

### 带描述的纵向步骤
```dart
YSteps(
  current: 2,
  direction: Axis.vertical,
  steps: [
    YStepItem(
      title: '账号注册',
      description: '填写基本信息',
    ),
    YStepItem(
      title: '身份验证',
      description: '上传身份证照片',
    ),
    YStepItem(
      title: '审核中',
      description: '预计 1-3 个工作日',
    ),
    YStepItem(
      title: '审核通过',
      description: '可以开始使用',
    ),
  ],
)
```

## 使用场景

- 订单流程展示
- 注册流程引导
- 任务进度展示
- 多步骤表单

## 注意事项

- current 从 0 开始计数
- 已完成的步骤显示对勾图标
- 当前步骤高亮显示
- 未完成的步骤显示序号
- 横向布局适合步骤较少的场景（3-5 步）
- 纵向布局适合步骤较多或需要详细描述的场景
- 支持深色模式自动适配

---

# YBreadcrumb 面包屑

页面层级导航组件。

## 组件说明

YBreadcrumb 是 Y-Design 的面包屑组件。用于展示当前页面在系统层级结构中的位置，并提供快速导航功能。

## 参数说明

| 参数 | 类型 | 默认值 | 是否必需 | 说明 |
| :--- | :--- | :--- | :--- | :--- |
| items | List\<YBreadcrumbItem\> | - | 是 | 面包屑项列表 |
| separator | Widget | Icon(Icons.chevron_right_rounded) | 否 | 分隔符 |

## YBreadcrumbItem 参数

| 参数 | 类型 | 默认值 | 是否必需 | 说明 |
| :--- | :--- | :--- | :--- | :--- |
| title | String | - | 是 | 面包屑文字 |
| onTap | VoidCallback? | null | 否 | 点击回调 |

## 代码示例

### 基础用法
```dart
YBreadcrumb(
  items: [
    YBreadcrumbItem(title: '首页'),
    YBreadcrumbItem(title: '商品列表'),
    YBreadcrumbItem(title: '商品详情'),
  ],
)
```

### 可点击导航
```dart
YBreadcrumb(
  items: [
    YBreadcrumbItem(
      title: '首页',
      onTap: () => Navigator.pushNamed(context, '/home'),
    ),
    YBreadcrumbItem(
      title: '分类',
      onTap: () => Navigator.pushNamed(context, '/category'),
    ),
    YBreadcrumbItem(
      title: '商品详情',
    ),
  ],
)
```

### 自定义分隔符
```dart
YBreadcrumb(
  separator: Text(' / ', style: TextStyle(color: Colors.grey)),
  items: [
    YBreadcrumbItem(title: '首页'),
    YBreadcrumbItem(title: '列表'),
    YBreadcrumbItem(title: '详情'),
  ],
)
```

## 使用场景

- 页面导航路径展示
- 多级分类导航
- 文件路径展示
- 层级结构导航

## 注意事项

- 最后一项会高亮显示且字重加粗
- 支持横向滚动，适配长路径
- 点击非最后一项可触发导航
- 最后一项通常不设置 onTap
- 支持深色模式自动适配
