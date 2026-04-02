# YCircularLoading 圆形加载

圆形加载指示器组件。

## 组件说明

YCircularLoading 是基于 Material CircularProgressIndicator 的自定义加载动画组件。支持自定义大小、颜色和描述文字，适用于页面或区域的加载状态展示。

## 参数说明

| 参数 | 类型 | 默认值 | 是否必需 | 说明 |
| :--- | :--- | :--- | :--- | :--- |
| message | String? | null | 否 | 加载描述文字 |
| size | double | 40.0 | 否 | 加载指示器的大小 |
| color | Color? | null | 否 | 加载指示器的颜色，未指定则使用主题色 |

## 代码示例

### 基础用法
```dart
YCircularLoading()
```

### 带描述文字
```dart
YCircularLoading(
  message: '加载中...',
)
```

### 自定义大小和颜色
```dart
YCircularLoading(
  size: 60.0,
  color: Colors.blue,
  message: '正在处理',
)
```

### 在页面中使用
```dart
class LoadingPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: YCircularLoading(
        message: '数据加载中...',
      ),
    );
  }
}
```

## 使用场景

- 页面初始加载
- 数据请求等待
- 异步操作进行中
- 内容区域加载状态

## 注意事项

- 组件会自动居中显示
- 未指定颜色时使用当前主题的 primaryColor
- 描述文字显示在加载指示器下方
- 适合用于全屏或区域加载状态
