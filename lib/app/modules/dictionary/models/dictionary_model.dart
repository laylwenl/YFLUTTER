/// 字典项数据结构
class DictionaryItem {
  final int id;
  final String typeCode;
  final String typeName;
  final String itemCode;
  final String itemName;
  final int sortOrder;
  final String? description;
  final int trashed;
  final String? createBy;
  final String? createTime;
  final String? updateBy;
  final String? updateTime;

  DictionaryItem({
    required this.id,
    required this.typeCode,
    required this.typeName,
    required this.itemCode,
    required this.itemName,
    required this.sortOrder,
    this.description,
    required this.trashed,
    this.createBy,
    this.createTime,
    this.updateBy,
    this.updateTime,
  });

  factory DictionaryItem.fromJson(Map<String, dynamic> json) {
    return DictionaryItem(
      id: json['id'] as int,
      typeCode: json['typeCode'] as String,
      typeName: json['typeName'] as String,
      itemCode: json['itemCode'] as String,
      itemName: json['itemName'] as String,
      sortOrder: json['sortOrder'] as int? ?? 0,
      description: json['description'] as String?,
      trashed: json['trashed'] as int? ?? 0,
      createBy: json['createBy'] as String?,
      createTime: json['createTime'] as String?,
      updateBy: json['updateBy'] as String?,
      updateTime: json['updateTime'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'typeCode': typeCode,
      'typeName': typeName,
      'itemCode': itemCode,
      'itemName': itemName,
      'sortOrder': sortOrder,
      'description': description,
      'trashed': trashed,
      'createBy': createBy,
      'createTime': createTime,
      'updateBy': updateBy,
      'updateTime': updateTime,
    };
  }
}

/// 字典选项格式（用于表单组件）
class DictionaryOption {
  final String label;
  final String value;
  final DictionaryItem? originalItem;

  DictionaryOption({
    required this.label,
    required this.value,
    this.originalItem,
  });

  Map<String, dynamic> toMap() {
    return {
      'label': label,
      'value': value,
    };
  }
}
