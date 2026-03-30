import '../../core/utils/app_logger.dart';

class OrganizationModel {
  final int? id;
  final String? name;
  final String? code;
  final String? path;
  final int? parentId;
  final int? sortOrder;
  final List<OrganizationModel>? children;

  OrganizationModel({
    this.id,
    this.name,
    this.code,
    this.path,
    this.parentId,
    this.sortOrder,
    this.children,
  });

  factory OrganizationModel.fromJson(Map<String, dynamic> json) {
    try {
      return OrganizationModel(
        id: json['id'] is int
            ? json['id'] as int
            : int.tryParse(json['id'].toString()),
        name: json['name']?.toString(),
        code: json['code']?.toString(),
        path: json['path']?.toString(),
        parentId: json['parentId'] is int
            ? json['parentId'] as int
            : int.tryParse(json['parentId']?.toString() ?? '0'),
        sortOrder: json['sortOrder'] is int
            ? json['sortOrder'] as int
            : int.tryParse(json['sortOrder']?.toString() ?? '0'),
        children: json['children'] != null && json['children'] is List
            ? (json['children'] as List)
                  .where((e) => e is Map<String, dynamic>)
                  .map(
                    (e) =>
                        OrganizationModel.fromJson(e as Map<String, dynamic>),
                  )
                  .toList()
            : null,
      );
    } catch (e, stackTrace) {
      AppLogger.e('解析OrganizationModel失败', error: e, stackTrace: stackTrace);
      rethrow;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'code': code,
      'path': path,
      'parentId': parentId,
      'sortOrder': sortOrder,
      'children': children?.map((e) => e.toJson()).toList(),
    };
  }
}
