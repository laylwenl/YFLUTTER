import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'home_provider.g.dart';

/// 首页数据状态模型
class HomeState {
  final List<String> items;
  final bool isLoading;
  final bool isLoadingMore;
  final bool hasMore;
  final int page;

  HomeState({
    this.items = const [],
    this.isLoading = true,
    this.isLoadingMore = false,
    this.hasMore = true,
    this.page = 1,
  });

  HomeState copyWith({
    List<String>? items,
    bool? isLoading,
    bool? isLoadingMore,
    bool? hasMore,
    int? page,
  }) {
    return HomeState(
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasMore: hasMore ?? this.hasMore,
      page: page ?? this.page,
    );
  }
}

@riverpod
class HomeNotifier extends _$HomeNotifier {
  @override
  FutureOr<HomeState> build() async {
    // 初始加载
    return _fetchData(1);
  }

  Future<HomeState> _fetchData(int page) async {
    // 模拟网络请求
    await Future.delayed(const Duration(seconds: 1));
    
    final newItems = List.generate(15, (index) => '示例项目 ${(page - 1) * 15 + index}');
    
    return HomeState(
      items: page == 1 ? newItems : [...state.value!.items, ...newItems],
      isLoading: false,
      isLoadingMore: false,
      hasMore: page < 3, // 假设只有3页
      page: page,
    );
  }

  /// 刷新数据
  Future<void> refresh() async {
    state = const AsyncLoading();
    state = AsyncData(await _fetchData(1));
  }

  /// 加载更多
  Future<void> loadMore() async {
    final currentState = state.value;
    if (currentState == null || !currentState.hasMore || currentState.isLoadingMore) return;

    state = AsyncData(currentState.copyWith(isLoadingMore: true));
    state = AsyncData(await _fetchData(currentState.page + 1));
  }
}
