# 页面切换动画使用指南

## 全局动画配置

在 `main.dart` 中已配置全局页面切换动画：

```dart
GetMaterialApp(
  defaultTransition: Transition.fadeIn,  // 淡入效果
  transitionDuration: const Duration(milliseconds: 300),
)
```

## GetX 内置动画类型

可以在路由配置中为单个页面指定动画：

```dart
GetPage(
  name: '/detail',
  page: () => DetailView(),
  transition: Transition.fadeIn,        // 淡入
  // transition: Transition.cupertino,  // iOS 风格
  // transition: Transition.rightToLeft, // 从右到左
  // transition: Transition.downToUp,   // 从下到上
  // transition: Transition.zoom,       // 缩放
  transitionDuration: Duration(milliseconds: 300),
)
```

## 自定义动画

使用 `CustomTransitions` 类提供的自定义动画：

### 1. 淡入 + 缩放
```dart
GetPage(
  name: '/detail',
  page: () => DetailView(),
  customTransition: CustomTransitions.fadeInScale,
  transitionDuration: Duration(milliseconds: 300),
)
```

### 2. 从右侧滑入
```dart
GetPage(
  name: '/detail',
  page: () => DetailView(),
  customTransition: CustomTransitions.slideFromRight,
  transitionDuration: Duration(milliseconds: 300),
)
```

### 3. 从底部滑入
```dart
GetPage(
  name: '/detail',
  page: () => DetailView(),
  customTransition: CustomTransitions.slideFromBottom,
  transitionDuration: Duration(milliseconds: 300),
)
```

### 4. 淡入 + 从右侧滑入（组合）
```dart
GetPage(
  name: '/detail',
  page: () => DetailView(),
  customTransition: CustomTransitions.fadeSlideFromRight,
  transitionDuration: Duration(milliseconds: 300),
)
```

## 在代码中使用

### 使用默认动画
```dart
Get.toNamed('/detail');
```

### 临时指定动画
```dart
Get.toNamed(
  '/detail',
  transition: Transition.fadeIn,
  duration: Duration(milliseconds: 300),
);
```

## 推荐使用场景

- **fadeIn**: 通用页面跳转，平滑自然
- **cupertino**: iOS 风格应用，从右到左
- **slideFromBottom**: 弹出式页面（如选择器、表单）
- **fadeInScale**: 强调重要页面（如详情页）
- **zoom**: 图片预览、放大效果

## 性能建议

1. 动画时长建议 250-350ms，过长会影响体验
2. 避免在低端设备上使用复杂动画
3. 列表页面建议使用简单的淡入或滑动动画
