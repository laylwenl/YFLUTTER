# YLoading 加载

加载状态展示组件。

## 组件说明

YLoading 是 Y-Design 的加载组件，基于 flutter_spinkit 实现。提供多种加载动画效果，支持全屏加载和区域加载两种模式。

## 组件列表

### YLoading - 基础加载组件

**参数说明：**

| 参数 | 类型 | 默认值 | 是否必需 | 说明 |
| :--- | :--- | :--- | :--- | :--- |
| text | String? | null | 否 | 加载描述文字 |
| size | double | 24.0 | 否 | 加载指示器大小 |
| color | Color | YDesignTokens.primary | 否 | 加载指示器颜色 |

### ListLoadingMore - 列表加载更多

**参数说明：**

| 参数 | 类型 | 默认值 | 是否必需 | 说明 |
| :--- | :--- | :--- | :--- | :--- |
| message | String | '加载中...' | 否 | 加载提示文字 |

### ListLoadingFinished - 列表加载完成

**参数说明：**

| 参数 | 类型 | 默认值 | 是否必需 | 说明 |
| :--- | :--- | :--- | :--- | :--- |
| message | String | '已加载全部数据' | 否 | 提示文字 |

## 静态方法

### YLoading.show - 全屏加载

显示全屏加载对话框。

**参数说明：**

| 参数 | 类型 | 默认值 | 是否必需 | 说明 |
| :--- | :--- | :--- | :--- | :--- |
| context | BuildContext | - | 是 | 上下文 |
| text | String | '加载中...' | 否 | 加载文字 |

## 代码示例

### 基础加载
```dart
YLoading(
  text: '加载中...',
)
```

### 自定义样式
```dart
YLoading(
  text: '正在处理',
  size: 40.0,
  color: Colors.blue,
)
```

### 全屏加载
```dart
// 显示加载
YLoading.show(context, text: '提交中...');

// 执行异步操作
await Future.delayed(Duration(seconds: 2));

// 关闭加载
Navigator.pop(context);
```

### 列表加载更多
```dart
ListView.builder(
  itemCount: items.length + 1,
  itemBuilder: (context, index) {
    if (index == items.length) {
      if (hasMore) {
        return ListLoadingMore();
      } else {
        return ListLoadingFinished();
      }
    }
    return ListTile(title: Text(items[index]));
  },
)
```

### 完整异步示例
```dart
Future<void> submitForm() async {
  // 显示加载
  YLoading.show(context, text: '提交中...');

  try {
    await api.submit();
    Navigator.pop(context); // 关闭加载
    YToast.success(context, '提交成功');
  } catch (e) {
    Navigator.pop(context); // 关闭加载
    YToast.error(context, '提交失败');
  }
}
```

## 使用场景

- 页面数据加载
- 表单提交等待
- 列表加载更多
- 异步操作进行中

## 注意事项

- YLoading.show 会显示模态对话框，需要手动调用 Navigator.pop 关闭
- ListLoadingMore 和 ListLoadingFinished 适合在列表底部使用
- 需要在 pubspec.yaml 中添加 flutter_spinkit 依赖
- 全屏加载会阻止用户操作，使用时注意用户体验
