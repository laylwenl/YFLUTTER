# Skeleton

骨架屏占位组件，在数据加载期间显示呼吸式闪光动画，提升用户感知到的加载速度。

## 特性

- 纯 Flutter 原生实现，无第三方依赖
- 闪光动画（Shimmer 效果），可配置颜色和速度
- 支持矩形、圆形外形
- 支持圆角、自定义尺寸

## 使用示例

```dart
// 文本行占位
Skeleton(width: 200, height: 16)

// 头像占位（圆形）
Skeleton(
  width: 48,
  height: 48,
  shape: BoxShape.circle,
)

// 图片块占位
Skeleton(
  width: double.infinity,
  height: 180,
  borderRadius: BorderRadius.circular(8),
)

// 卡片骨架屏组合示例
Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    Row(
      children: [
        Skeleton(width: 48, height: 48, shape: BoxShape.circle),
        const SizedBox(width: 12),
        Column(
          children: [
            Skeleton(width: 120, height: 14),
            const SizedBox(height: 6),
            Skeleton(width: 80, height: 12),
          ],
        ),
      ],
    ),
    const SizedBox(height: 12),
    Skeleton(width: double.infinity, height: 16),
    const SizedBox(height: 6),
    Skeleton(width: 200, height: 16),
  ],
)
```

## 参数说明

| 参数 | 类型 | 默认值 | 说明 |
|------|------|--------|------|
| `width` | `double?` | - | 宽度（不设置则撑满父容器） |
| `height` | `double?` | - | 高度 |
| `shape` | `BoxShape` | `BoxShape.rectangle` | 形状（矩形或圆形） |
| `borderRadius` | `BorderRadius?` | - | 圆角（shape 为 rectangle 时生效） |
| `baseColor` | `Color` | `Color(0xFFE0E0E0)` | 基础底色 |
| `highlightColor` | `Color` | `Color(0xFFF5F5F5)` | 高亮闪光色 |
| `duration` | `Duration` | `1500ms` | 动画周期 |
