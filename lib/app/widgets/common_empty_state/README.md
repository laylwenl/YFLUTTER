# CommonEmptyState 公共空状态组件

## 功能说明

用于展示无数据、加载失败等异常状态的公共组件，基于 Bruno 的 `BrnAbnormalStateWidget` 封装。

## 使用方式

### 1. 基本用法

```dart
// 无数据状态（默认）
CommonEmptyState.noData()

// 加载失败状态（带重试按钮）
CommonEmptyState.error(
  onRetry: () {
    // 重试逻辑
  },
)
```

### 2. 自定义文本

```dart
// 自定义标题
CommonEmptyState.noData(
  title: '暂无考试记录',
)

// 自定义按钮文本
CommonEmptyState.error(
  title: '加载失败',
  buttonText: '重新加载',
  onRetry: () {
    // 重试逻辑
  },
)
```

### 3. 完全自定义

```dart
CommonEmptyState(
  title: '自定义标题',
  buttonText: '自定义按钮',
  onRetry: () {
    // 自定义操作
  },
  imagePath: 'assets/image/custom.png',
  isCenterVertical: true,
)
```

## 参数说明

| 参数 | 类型 | 默认值 | 说明 |
|------|------|--------|------|
| title | String? | null | 标题文本 |
| buttonText | String? | null | 按钮文本，为 null 时不显示按钮 |
| onRetry | VoidCallback? | null | 点击按钮的回调 |
| imagePath | String? | null | 图片路径 |
| isCenterVertical | bool | true | 是否垂直居中 |

## 工厂方法

### noData()
无数据状态，默认显示"暂无数据"，不显示按钮

### error()
加载失败状态，默认显示"获取数据失败，请重试"和"请点击页面重试"按钮

## 使用示例

### 在列表中使用

```dart
// 在 CommonListView 中使用
CommonListView<ExamRecord>(
  items: controller.recordList,
  isLoading: controller.isLoadingRecord.value,
  hasMore: controller.hasMoreRecord.value,
  onLoadMore: controller.loadMoreRecord,
  emptyWidget: CommonEmptyState.noData(
    title: '暂无考试记录',
  ),
  itemBuilder: (context, item, index) {
    return ExamRecordCard(record: item);
  },
)
```

### 在条件渲染中使用

```dart
Obx(() {
  if (controller.isLoading.value) {
    return const Center(child: CircularProgressIndicator());
  }
  
  if (controller.hasError.value) {
    return CommonEmptyState.error(
      onRetry: controller.fetchData,
    );
  }
  
  if (controller.dataList.isEmpty) {
    return CommonEmptyState.noData();
  }
  
  return ListView.builder(...);
})
```

## 注意事项

1. 图片资源需要确保存在于 `assets/image/` 目录
2. 如果不需要按钮，将 `buttonText` 和 `onRetry` 设为 null
3. 组件会自动垂直居中，适合在整个页面或大容器中使用
