/// 字典类型常量
/// 
/// 定义系统中使用的所有字典类型代码，方便统一管理和引用
class DictionaryTypes {
  DictionaryTypes._();

  /// 食品类别
  static const String foodCategory = 'FOOD_CATEGORY';

  /// 食品来源
  static const String foodSource = 'FOOD_SOURCE';

  /// 是否清真
  static const String isHalal = 'IS_HALAL';

  /// 企业类别
  static const String enterpriseCategory = 'ENTERPRISE_CATEGORY';

  /// 企业类型
  static const String enterpriseType = 'ENTERPRISE_TYPE';

  /// 企业状态
  static const String enterpriseStatus = 'ENTERPRISE_STATUS';

  /// OCR 识别类型
  static const String ocrType = 'OCR_TYPE';

  /// 采购凭证类型
  static const String voucherType = 'VOUCHER_TYPE';

  /// 验收结果
  static const String acceptResult = 'ACCEPT_RESULT';

  /// 所有字典类型列表（用于预加载）
  static const List<String> all = [
    foodCategory,
    foodSource,
    isHalal,
    enterpriseCategory,
    enterpriseType,
    enterpriseStatus,
    ocrType,
    voucherType,
    acceptResult,
  ];

  /// 常用字典类型列表（用于应用启动时预加载）
  static const List<String> common = [
    foodCategory,
    foodSource,
    isHalal,
    voucherType,
    acceptResult,
  ];
}
