# YSkeleton 骨架屏

内容加载占位组件。

## 组件说明

YSkeleton 是 Y-Design 的骨架屏组件，用于在内容加载时显示占位动画。通过渐变动画模拟内容加载过程，提升用户体验。

## 参数说明

| 参数 | 类型 | 默认值 | 是否必需 | 说明 |
| :--- | :--- | :--- | :--- | :--- |
| width | double? | null | 否 | 宽度 |
| height | double? | null | 否 | 高度 |
| borderRadius | BorderRadiusGeometry? | BorderRadius.circular(4) | 否 | 圆角 |
| shape | BoxShape | BoxShape.rectangle | 否 | 形状：rectangle(矩形)、circle(圆形) |
| baseColor | Color | Color(0xFFE0E0E0) | 否 | 基础颜色 |
| highlightColor | Color | Color(0xFFF5F5F5) | 否 | 高亮颜色 |
| duration | Duration | Duration(milliseconds: 1500) | 否 | 动画周期 |

## 代码示例

### 基础用法
```dart
YSkeleton(
  width: 200,
  height: 20,
)
```

### 圆形骨架
```dart
YSkeleton(
  width: 60,
  height: 60,
  shape: BoxShape.circle,
)
```

### 自定义圆角
```dart
YSkeleton(
  width: 100,
  height: 100,
  borderRadius: BorderRadius.circular(12),
)
```

### 自定义颜色
```dart
YSkeleton(
  width: 200,
  height: 20,
  baseColor: Colors.grey[300]!,
  highlightColor: Colors.grey[100]!,
)
```

### 列表骨架屏
```dart
class ListSkeleton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: 5,
      itemBuilder: (context, index) {
        return Padding(
          padding: EdgeInsets.all(16),
          child: Row(
            children: [
              YSkeleton(
                width: 60,
                height: 60,
                shape: BoxShape.circle,
              ),
              SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    YSkeleton(width: double.infinity, height: 16),
                    SizedBox(height: 8),
                    YSkeleton(width: 200, height: 14),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
```

### 卡片骨架屏
```dart
class CardSkeleton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return YCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          YSkeleton(width: double.infinity, height: 200),
          SizedBox(height: 16),
          YSkeleton(width: double.infinity, height: 20),
          SizedBox(height: 8),
          YSkeleton(width: 150, height: 16),
        ],
      ),
    );
  }
}
```

### 条件渲染
```dart
class DataDisplay extends StatelessWidget {
  final bool isLoading;
  final String data;

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return YSkeleton(width: 200, height: 20);
    }
    return Text(data);
  }
}
```

## 使用场景

- 列表数据加载
- 卡片内容加载
- 详情页加载
- 任何需要占位的加载场景

## 注意事项

- 骨架屏会持续播放渐变动画
- 圆形骨架（shape: BoxShape.circle）时 borderRadius 无效
- 建议骨架屏的尺寸和布局与实际内容保持一致
- 动画会自动循环播放
- 组件会在 dispose 时自动清理动画资源
