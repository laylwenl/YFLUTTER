# 搜索防抖功能重构总结

## 概述
为企业档案、供应商档案、食品档案和文件管理页面添加了自动搜索和防抖功能，并通过创建通用 Mixin 来复用分页列表逻辑。

## 主要改动

### 1. 创建通用分页 Mixin
**文件**: `lib/app/core/mixins/pagination_mixin.dart`

封装了分页列表的通用逻辑：
- 分页加载（pageNum, pageSize, hasMore）
- 加载状态管理（isLoading, isLoadingMore）
- 搜索功能（searchKeyword）
- 防抖搜索（autoSearch，默认 500ms）
- 列表数据管理（items）
- 加载更多逻辑

**核心方法**：
- `loadList()` - 加载列表数据
- `search()` - 立即搜索
- `autoSearch()` - 防抖搜索
- `loadMore()` - 加载更多
- `refresh()` - 刷新列表
- `fetchData()` - 抽象方法，由子类实现具体的数据获取逻辑

### 2. 重构控制器使用 Mixin

#### 企业档案控制器
**文件**: `lib/app/modules/supervision/enterprise_archive/controllers/enterprise_archive_controller.dart`
- 使用 `PaginationMixin<SupplierModel>`
- 实现 `fetchData()` 方法
- 保留原有方法名以兼容视图层

#### 供应商档案控制器
**文件**: `lib/app/modules/shared/supplier_archive/controllers/supplier_archive_controller.dart`
- 使用 `PaginationMixin<SupplierModel>`
- 实现 `fetchData()` 方法
- 简化了代码逻辑

#### 食品档案控制器
**文件**: `lib/app/modules/shared/food_archive/controllers/food_archive_controller.dart`
- 使用 `PaginationMixin<FoodModel>`
- 实现 `fetchData()` 方法
- 保留了调试日志

#### 文件管理控制器
**文件**: `lib/app/modules/supervision/file_management/controllers/supervision_file_management_controller.dart`
- 添加防抖定时器
- 新增 `autoSearch()` 方法
- 在 `onClose()` 中清理定时器

### 3. 更新 CommonSearchBar 组件
**文件**: `lib/app/widgets/common_search_bar/common_search_bar.dart`

新增参数：
- `enableAutoSearch` - 是否启用自动搜索（默认 false）
- `debounceMilliseconds` - 防抖延迟时间（默认 500ms）

当 `enableAutoSearch` 为 true 时，输入框内容变化会自动触发防抖搜索。

### 4. 更新视图层

#### 企业档案视图
**文件**: `lib/app/modules/supervision/enterprise_archive/views/enterprise_archive_view.dart`
- TextField 的 `onSubmitted` 改为 `onChanged`
- 调用 `controller.autoSearch(value)`

#### 供应商档案视图
**文件**: `lib/app/modules/shared/supplier_archive/views/supplier_archive_view.dart`
- CommonSearchBar 添加 `enableAutoSearch: true`
- `onSearch` 调用 `controller.autoSearch(text)`

#### 食品档案视图
**文件**: `lib/app/modules/shared/food_archive/views/food_archive_view.dart`
- CommonSearchBar 添加 `enableAutoSearch: true`
- `onSearch` 调用 `controller.autoSearch(text)`

#### 文件管理视图
**文件**: `lib/app/modules/supervision/file_management/views/supervision_file_management_view.dart`
- TextField 的 `onChanged` 调用 `controller.autoSearch()`

## 优势

### 代码复用
- 通过 Mixin 封装了分页列表的通用逻辑
- 减少了重复代码
- 统一了分页列表的实现方式

### 用户体验提升
- 自动搜索：用户输入时自动触发搜索，无需点击搜索按钮
- 防抖优化：避免频繁请求接口，减少服务器压力
- 响应更快：输入停止 500ms 后自动搜索

### 可维护性
- 统一的接口和实现
- 易于扩展和修改
- 清晰的职责划分

## 使用示例

### 使用 PaginationMixin

```dart
class MyController extends GetxController with PaginationMixin<MyModel> {
  final MyRepository _repository = MyRepository();
  
  @override
  void onInit() {
    super.onInit();
    loadList(); // 初始加载
  }
  
  @override
  Future<(List<MyModel>, int)> fetchData({
    required int pageNum,
    required int pageSize,
    String? keyword,
    Map<String, dynamic>? extraParams,
  }) async {
    final result = await _repository.getList(
      pageNum: pageNum,
      pageSize: pageSize,
      keyword: keyword,
    );
    return (result.list, result.total);
  }
}
```

### 在视图中使用

```dart
// 使用 CommonSearchBar
CommonSearchBar(
  hintText: '搜索',
  enableAutoSearch: true, // 启用自动搜索
  onSearch: (text) {
    controller.autoSearch(text);
  },
)

// 或使用 TextField
TextField(
  onChanged: (value) {
    controller.autoSearch(value);
  },
)
```

## 注意事项

1. 防抖时间默认为 500ms，可根据实际需求调整
2. 所有使用防抖的控制器都需要在 `onClose()` 中清理定时器
3. Mixin 中的 `items` 是通用列表，子类可以通过 getter 提供更具体的名称
4. `fetchData()` 方法返回元组 `(List<T>, int)`，分别是列表数据和总数
