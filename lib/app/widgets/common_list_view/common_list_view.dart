import 'package:cloud_coding_archiving/app/core/constants/app_constants.dart';
import 'package:flutter/material.dart';

/// 通用列表组件，支持下拉刷新、上拉加载更多
class CommonListView extends StatefulWidget {
  /// 列表项总数
  final int itemCount;

  /// 是否正在加载初始数据
  final bool isLoading;

  /// 是否正在加载更多数据
  final bool isLoadingMore;

  /// 是否还有更多数据
  final bool hasMore;

  /// 列表是否为空
  final bool isEmpty;

  /// 空状态显示的文本
  final String emptyText;

  /// 自定义空状态组件（优先级高于 emptyText）
  final Widget? emptyWidget;

  /// 列表项构建器
  final IndexedWidgetBuilder itemBuilder;

  /// 下拉刷新回调
  final Future<void> Function() onRefresh;

  /// 上拉加载更多回调
  final VoidCallback onLoadMore;

  /// 列表的padding
  final EdgeInsets? padding;

  /// 分割线
  final Widget? separator;

  /// 是否显示分割线
  final bool showSeparator;

  const CommonListView({
    Key? key,
    required this.itemCount,
    required this.isLoading,
    required this.isLoadingMore,
    required this.hasMore,
    required this.isEmpty,
    required this.itemBuilder,
    required this.onRefresh,
    required this.onLoadMore,
    this.emptyText = '暂无数据',
    this.emptyWidget,
    this.padding = const EdgeInsets.symmetric(
      horizontal: AppConstants.spacingMedium,
    ),
    this.separator,
    this.showSeparator = false,
  }) : super(key: key);

  @override
  State<CommonListView> createState() => _CommonListViewState();
}

class _CommonListViewState extends State<CommonListView> {
  bool _isLoadingMoreTriggered = false;

  @override
  Widget build(BuildContext context) {
    // 获取系统导航栏高度
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    // 初始加载状态
    if (widget.isLoading && widget.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    // 空状态
    if (widget.isEmpty) {
      return widget.emptyWidget ?? Center(child: Text(widget.emptyText));
    }

    // 列表
    return RefreshIndicator(
      onRefresh: widget.onRefresh,
      child: NotificationListener<ScrollNotification>(
        onNotification: (ScrollNotification scrollInfo) {
          // 防止多次触发加载
          if (scrollInfo.metrics.pixels == scrollInfo.metrics.maxScrollExtent) {
            if (!_isLoadingMoreTriggered &&
                !widget.isLoadingMore &&
                widget.hasMore) {
              _isLoadingMoreTriggered = true;
              widget.onLoadMore();
              // 延迟重置标志，避免快速重复触发
              Future.delayed(const Duration(milliseconds: 500), () {
                _isLoadingMoreTriggered = false;
              });
            }
          }
          return false;
        },
        child: ListView.separated(
          padding:
              (widget.padding ??
                      const EdgeInsets.symmetric(
                        horizontal: AppConstants.spacingMedium,
                        vertical: AppConstants.spacingMedium,
                      ))
                  .copyWith(
                    bottom:
                        (widget.padding?.bottom ?? AppConstants.spacingMedium) +
                        bottomPadding,
                  ),
          itemCount:
              widget.itemCount +
              (widget.isLoadingMore ? 1 : 0) +
              (widget.hasMore ? 0 : 1),
          separatorBuilder: (context, index) {
            // 最后一项不显示分割线
            if (index ==
                widget.itemCount - 1 + (widget.isLoadingMore ? 1 : 0)) {
              return const SizedBox.shrink();
            }
            return widget.separator ?? const SizedBox.shrink();
          },
          itemBuilder: (context, index) {
            // 加载更多指示器
            if (index == widget.itemCount) {
              if (widget.isLoadingMore) {
                return Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: AppConstants.spacingMedium,
                  ),
                  child: Center(
                    child: Column(
                      children: const [
                        CircularProgressIndicator(),
                        SizedBox(height: AppConstants.spacingMedium),
                        Text('加载中...'),
                      ],
                    ),
                  ),
                );
              } else if (!widget.hasMore) {
                return Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: AppConstants.spacingMedium,
                  ),
                  child: Center(
                    child: Text(
                      '已加载全部数据',
                      style: TextStyle(color: Colors.grey[600], fontSize: 14),
                    ),
                  ),
                );
              }
              return const SizedBox.shrink();
            }

            return widget.itemBuilder(context, index);
          },
        ),
      ),
    );
  }
}
