import 'package:freezed_annotation/freezed_annotation.dart';

part 'page_data.freezed.dart';
part 'page_data.g.dart';

/// 分页数据模型
///
/// 泛型分页容器，适配常见后端分页响应格式。
///
/// 示例：
/// ```dart
/// final page = PageData<User>.fromJson(json, (e) => User.fromJson(e));
/// ```
@Freezed(genericArgumentFactories: true)
class PageData<T> with _$PageData<T> {
  const factory PageData({
    /// 数据列表
    @Default([]) List<T> records,

    /// 当前页码（从 1 开始）
    @Default(1) int current,

    /// 每页数量
    @Default(20) int size,

    /// 总记录数
    @Default(0) int total,

    /// 总页数
    @Default(0) int pages,
  }) = _PageData;

  factory PageData.fromJson(Map<String, dynamic> json, T Function(Object?) fromJsonT) =>
      _$PageDataFromJson(json, fromJsonT);
}

extension PageDataX<T> on PageData<T> {
  /// 是否有下一页
  bool get hasNextPage => current < pages;

  /// 是否为第一页
  bool get isFirstPage => current == 1;

  /// 是否为空
  bool get isEmpty => records.isEmpty;
}
