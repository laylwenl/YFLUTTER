/// API 响应基类
class ApiResponse<T> {

  ApiResponse({
    required this.code,
    required this.msg,
    this.data,
  });

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic)? fromJsonT,
  ) {
    return ApiResponse<T>(
      code: json['code'] as int? ?? 0,
      msg: json['msg'] as String? ?? json['message'] as String? ?? '',
      data: fromJsonT != null
          ? fromJsonT(json['data'])
          : json['data'] as T?,
    );
  }
  final int code;
  final String msg;
  final T? data;

  bool get isSuccess => code == 200;
}

/// 分页数据
class PageData<T> {

  PageData({
    required this.total,
    required this.list,
    this.pageNum = 1,
    this.pageSize = 10,
  });

  factory PageData.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) fromJsonT,
  ) {
    return PageData<T>(
      total: json['total'] as int? ?? 0,
      list: (json['list'] as List<dynamic>?)
              ?.map((e) => fromJsonT(e as Map<String, dynamic>))
              .toList() ??
          [],
      pageNum: json['pageNum'] as int? ?? 1,
      pageSize: json['pageSize'] as int? ?? 10,
    );
  }

  /// 创建空的分页数据
  factory PageData.empty({int pageNum = 1, int pageSize = 10}) {
    return PageData<T>(
      total: 0,
      list: [],
      pageNum: pageNum,
      pageSize: pageSize,
    );
  }
  final int total;
  final List<T> list;
  final int pageNum;
  final int pageSize;

  /// 是否还有更多数据
  /// 计算方式：当前页码 * 每页数量 < 总数
  bool get hasMore => (pageNum * pageSize) < total;

  /// 安全地从可能为null的数据创建PageData
  /// 如果data为null，返回空的分页数据
  static PageData<T> fromJsonSafe<T>(
    dynamic data,
    T Function(Map<String, dynamic>) fromJsonT, {
    int pageNum = 1,
    int pageSize = 10,
  }) {
    if (data == null) {
      return PageData<T>.empty(pageNum: pageNum, pageSize: pageSize);
    }
    return PageData<T>.fromJson(
      data as Map<String, dynamic>,
      fromJsonT,
    );
  }
}

/// 分页参数
class PageParams {

  PageParams({
    this.pageNum = 1,
    this.pageSize = 10,
  });
  final int pageNum;
  final int pageSize;

  Map<String, dynamic> toJson() {
    return {
      'pageNum': pageNum,
      'pageSize': pageSize,
    };
  }
}
