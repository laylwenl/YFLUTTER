# YFlutter 公共组件库文档

欢迎使用 YFlutter 框架。本项目采用严谨的组件化设计，所有公共组件均以 `Y` 为前缀，旨在提供统一的视觉语言、交互体验和高性能的性能表现。

## 核心设计理念

1.  **品牌一致性**：所有组件名以 `Y` 开头，方便在代码中快速识别并与官方 Material 组件区分。
2.  **解耦与复用**：每个组件高度独立，遵循单一职责原则。
3.  **开发效率**：提供常用业务场景的预设，减少重复劳动。

---

## 组件分类概览

### 1. 通用组件 (General)
提供布局的基础搭建。

| 组件名 | 说明 | 主要参数 |
| :--- | :--- | :--- |
| `YAppBar` | 统一顶部导航栏 | `title`, `actions`, `showLeading` |
| `YCard` | 内容卡片容器 | `title`, `content`, `onTap`, `margin` |
| `YSectionTitle` | 区块/模块标题 | `title`, `showDivider` |
| `YScaffold` | 安全区域脚手架 | `appBar`, `body`, `bottomNavigationBar` |
| `YNetworkImage` | 增强型网络图片 | `imageUrl`, `placeholder`, `errorWidget` |

### 2. 交互组件 (Interaction)
处理用户输入与选择交互。

| 组件名 | 说明 | 主要参数 |
| :--- | :--- | :--- |
| `YSearchBar` | 搜索输入框 | `hintText`, `onSearch`, `onClear` |
| `YCalendarPicker` | 日历选择组件 | `initialDate`, `onChanged`, `mode` |
| `YDatePicker` | 日期/时间选择器 | `onConfirm`, `type` (Date/Time/Full) |
| `YSinglePicker` | 单选列表选择器 | `options`, `onSelected`, `title` |
| `YPopupMenu` | 顶部浮动菜单 | `items`, `onItemSelected` |

### 3. 反馈组件 (Feedback)
向用户传达状态、进度或警告。

| 组件名 | 说明 | 主要参数 |
| :--- | :--- | :--- |
| `YLoading` | 全屏/局部的加载遮罩 | `message`, `size`, `color` |
| `YCircularLoading` | 环状加载进度条 | `size`, `color` |
| `YDialog` | 样式统一的对话框 | `title`, `message`, `confirmText`, `cancelText` |
| `YEmptyState` | 空状态/缺省页 | `title`, `icon`, `onRetry` |
| `YSkeleton` | 加载期骨架占位图 | `width`, `height`, `shape` |

### 4. 数据展示 (Data Display)
承载大规模数据的滚动与预览。

| 组件名 | 说明 | 主要参数 |
| :--- | :--- | :--- |
| `YListView` | 增强列表视图 | `itemCount`, `isLoading`, `hasMore`, `isEmpty`, `onRefresh`, `onLoadMore` |
| `YImagePreview` | 高级图片大图预览 | `imageUrl`, `enableRotation` |
| `YGalleryPreview` | 九宫格多图预览 | `imageUrls`, `onItemTap` |

---

## 快速上手

### 1. 统一引用方式
推荐使用 `index.dart` 一键导入所有组件：

```dart
import 'package:y_flutter/app/widgets/index.dart';

// 然后在 build 方法中直接使用
return YScaffold(
  appBar: YAppBar(title: '我的页面'),
  body: YCard(
    title: '示例卡片',
    content: Text('欢迎使用 YFlutter'),
  ),
);
```

---

## 演示入口

登录成功后，您可以点击首页查看**组件全集**，进入每个组件的“演示详情页”查看实时运行效果。
