import '../models/dictionary_model.dart';

/// 字典数据转换工具类
class DictionaryUtils {
  /// 将字典数据转换为表单组件需要的选项格式
  /// @param items 字典项数组
  /// @param valueField 使用 itemCode 还是 itemName 作为 value，默认为 itemCode
  /// @param labelField 使用 itemName 还是 itemCode 作为 label，默认为 itemName
  /// @param sort 是否按 sortOrder 排序，默认为 true
  /// @returns 表单选项数组
  static List<DictionaryOption> transformToOptions(
    List<DictionaryItem> items, {
    String valueField = 'itemCode',
    String labelField = 'itemName',
    bool sort = true,
  }) {
    // 如果需要排序，按 sortOrder 排序
    final sortedItems = sort 
        ? (items.toList()..sort((a, b) => a.sortOrder.compareTo(b.sortOrder))) 
        : items;

    // 转换为选项格式
    return sortedItems.map((item) {
      final value = valueField == 'itemCode' ? item.itemCode : item.itemName;
      final label = labelField == 'itemName' ? item.itemName : item.itemCode;
      
      return DictionaryOption(
        label: label,
        value: value,
        originalItem: item,
      );
    }).toList();
  }

  /// 将字典选项转换为 Map 格式（用于 CommonSinglePicker）
  /// @param options 字典选项数组
  /// @returns Map 格式的选项数组
  static List<Map<String, dynamic>> transformOptionsToMap(List<DictionaryOption> options) {
    return options.map((option) => option.toMap()).toList();
  }

  /// 匹配单个字典值对应的标签
  /// @param value 要匹配的值
  /// @param options 字典选项数组
  /// @param fallback 回退值（匹配失败时使用）
  /// @returns 匹配到的标签文本或回退值
  static String matchLabel(
    String? value,
    List<DictionaryOption> options, {
    String fallback = '',
  }) {
    if (value == null || value.isEmpty) return fallback;
    
    final matched = options.firstWhere(
      (item) => item.value == value,
      orElse: () => DictionaryOption(label: fallback, value: ''),
    );
    
    return matched.label.isNotEmpty ? matched.label : fallback;
  }

  /// 匹配多个字典值对应的标签（逗号分隔）
  /// @param valueStr 要匹配的值字符串（逗号分隔）
  /// @param options 字典选项数组
  /// @param fallback 回退值（匹配失败时使用）
  /// @param joinSeparator 多个匹配结果之间的连接符，默认为 '、'
  /// @returns 匹配到的标签文本（多个用连接符连接）或回退值
  static String matchMultipleLabels(
    String? valueStr,
    List<DictionaryOption> options, {
    String fallback = '',
    String joinSeparator = '、',
  }) {
    if (valueStr == null || valueStr.isEmpty) return fallback;
    
    final codes = valueStr.split(',').map((item) => item.trim()).where((item) => item.isNotEmpty).toList();
    
    if (codes.isEmpty) return fallback;
    
    final names = codes
        .map((code) => options.firstWhere(
              (item) => item.value == code,
              orElse: () => DictionaryOption(label: code, value: code),
            ).label)
        .where((label) => label.isNotEmpty)
        .toList();
    
    if (names.isNotEmpty) {
      return names.join(joinSeparator);
    }
    
    return fallback.isNotEmpty ? fallback : valueStr;
  }
}
