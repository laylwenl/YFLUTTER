import 'dart:async';
import 'package:get/get.dart';

/// 分页列表通用 Mixin
/// 提供分页加载、搜索防抖等通用功能
mixin PaginationMixin<T> on GetxController {
  // 列表数据
  final RxList<T> items = <T>[].obs;

  // 加载状态
  final isLoading = false.obs;
  final isLoadingMore = false.obs;
  final hasMore = true.obs;

  // 分页参数
  int pageNum = 1;
  int pageSize = 10;
  String searchKeyword = '';

  // 防抖定时器
  Timer? _debounceTimer;

  /// 获取列表数据的抽象方法，由子类实现
  /// 返回 (列表数据, 总数)
  Future<(List<T>, int)> fetchData({
    required int pageNum,
    required int pageSize,
    String? keyword,
    Map<String, dynamic>? extraParams,
  });

  /// 加载列表
  Future<void> loadList({
    bool isRefresh = false,
    Map<String, dynamic>? extraParams,
  }) async {
    if (isRefresh) {
      pageNum = 1;
      hasMore.value = true;
    }

    if (!hasMore.value && !isRefresh) {
      return;
    }

    if (pageNum == 1) {
      isLoading.value = true;
    } else {
      isLoadingMore.value = true;
    }

    try {
      final (list, total) = await fetchData(
        pageNum: pageNum,
        pageSize: pageSize,
        keyword: searchKeyword.isEmpty ? null : searchKeyword,
        extraParams: extraParams,
      );

      if (isRefresh) {
        items.value = list;
      } else {
        items.addAll(list);
      }

      final loadedCount = items.length;
      hasMore.value = loadedCount < total;

      if (hasMore.value) {
        pageNum++;
      }
    } catch (e) {
      rethrow;
    } finally {
      isLoading.value = false;
      isLoadingMore.value = false;
    }
  }

  /// 搜索（立即执行）
  Future<void> search(
    String keyword, {
    Map<String, dynamic>? extraParams,
  }) async {
    searchKeyword = keyword;
    pageNum = 1;
    hasMore.value = true;
    await loadList(isRefresh: true, extraParams: extraParams);
  }

  /// 自动搜索（带防抖）
  void autoSearch(
    String keyword, {
    Duration debounce = const Duration(milliseconds: 500),
    Map<String, dynamic>? extraParams,
  }) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(debounce, () {
      search(keyword, extraParams: extraParams);
    });
  }

  /// 加载更多
  void loadMore({Map<String, dynamic>? extraParams}) {
    if (hasMore.value && !isLoadingMore.value) {
      loadList(extraParams: extraParams);
    }
  }

  /// 刷新列表
  @override
  Future<void> refresh({Map<String, dynamic>? extraParams}) async {
    await loadList(isRefresh: true, extraParams: extraParams);
  }

  /// 清理资源
  void disposePagination() {
    _debounceTimer?.cancel();
  }

  @override
  void onClose() {
    disposePagination();
    super.onClose();
  }
}
