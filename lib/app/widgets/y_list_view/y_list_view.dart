import 'package:easy_refresh/easy_refresh.dart';
import 'package:flutter/material.dart';
import 'package:y_flutter/app/core/constants/app_constants.dart';
import 'package:y_flutter/app/widgets/y_loading/y_loading.dart';

/// 通用列表组件，支持下拉刷新、上拉加载更多
///
/// 基于 [EasyRefresh] 封装
class YListView extends StatefulWidget {
  const YListView({
    required this.itemCount,
    required this.isLoading,
    required this.hasMore,
    required this.isEmpty,
    required this.itemBuilder,
    required this.onRefresh,
    required this.onLoadMore,
    super.key,
    this.emptyText = '暂无数据',
    this.emptyWidget,
    this.padding = const EdgeInsets.symmetric(horizontal: AppConstants.spacingMedium),
    this.separator,
    this.showSeparator = false,
  });

  /// 列表项总数
  final int itemCount;

  /// 是否正在加载初始数据
  final bool isLoading;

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

  @override
  State<YListView> createState() => _YListViewState();
}

class _YListViewState extends State<YListView> {
  final EasyRefreshController _controller = EasyRefreshController(
    controlFinishRefresh: true,
    controlFinishLoad: true,
  );

  @override
  void didUpdateWidget(covariant YListView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.hasMore && oldWidget.hasMore) {
      _controller.finishLoad(IndicatorResult.noMore);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // 获取系统导航栏高度
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    // 初始加载状态
    if (widget.isLoading && widget.isEmpty) {
      return const YLoading(message: '加载中...');
    }

    Widget content;
    // 空状态
    if (widget.isEmpty) {
      content = widget.emptyWidget ??
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.receipt_long, size: 60, color: Color(0xFFCCCCCC)),
                const SizedBox(height: 16),
                Text(widget.emptyText, style: const TextStyle(color: Color(0xFF999999))),
              ],
            ),
          );
      // 空列表时也允许下拉刷新
      return EasyRefresh(
        controller: _controller,
        header: const ClassicHeader(
          dragText: '下拉刷新',
          armedText: '释放刷新',
          readyText: '正在刷新...',
          processingText: '正在刷新...',
          processedText: '刷新完成',
        ),
        onRefresh: () async {
          await widget.onRefresh();
          _controller.finishRefresh();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Container(
            constraints: BoxConstraints(
              minHeight: MediaQuery.of(context).size.height * 0.5,
            ),
            child: content,
          ),
        ),
      );
    }

    // 正常列表
    return EasyRefresh(
      controller: _controller,
      header: const ClassicHeader(
        dragText: '下拉刷新',
        armedText: '释放刷新',
        readyText: '正在刷新...',
        processingText: '正在刷新...',
        processedText: '刷新完成',
        messageText: '最后更新于 %T',
      ),
      footer: const ClassicFooter(
        dragText: '上拉加载',
        armedText: '释放加载',
        readyText: '正在加载...',
        processingText: '正在加载...',
        processedText: '加载完成',
        noMoreText: '没有更多数据了',
        messageText: '最后拉取于 %T',
      ),
      onRefresh: () async {
        await widget.onRefresh();
        _controller.finishRefresh();
        _controller.resetFooter();
      },
      onLoad: () {
        if (!widget.hasMore) {
          _controller.finishLoad(IndicatorResult.noMore);
          return;
        }
        widget.onLoadMore();
        // Since it's a VoidCallback, we cannot await it directly.
        // It relies on state updates to finish loading if needed.
        // Ideally, state updates will call controller.finishLoad.
      },
      child: ListView.separated(
        padding: (widget.padding ??
                const EdgeInsets.symmetric(
                  horizontal: AppConstants.spacingMedium,
                  vertical: AppConstants.spacingMedium,
                ))
            .copyWith(
          bottom: (widget.padding?.bottom ?? AppConstants.spacingMedium) + bottomPadding,
        ),
        itemCount: widget.itemCount,
        separatorBuilder: (context, index) {
          if (!widget.showSeparator) {
            return const SizedBox.shrink();
          }
          return widget.separator ?? const Divider(height: 1, color: Color(0xFFEEEEEE));
        },
        itemBuilder: (context, index) {
          return widget.itemBuilder(context, index);
        },
      ),
    );
  }
}
