import 'package:get/get.dart';
import '../models/dictionary_model.dart';
import '../providers/dictionary_provider.dart';
import '../utils/dictionary_utils.dart';
import '../../../core/utils/app_logger.dart';

/// 字典控制器 - 管理字典数据缓存
class DictionaryController extends GetxController {
  final DictionaryProvider _provider = DictionaryProvider();
  
  // 字典数据缓存 Map<typeCode, List<DictionaryItem>>
  final _cache = <String, List<DictionaryItem>>{}.obs;
  
  // 字典选项缓存 Map<typeCode, List<DictionaryOption>>
  final _optionsCache = <String, List<DictionaryOption>>{}.obs;
  
  // 加载状态 Map<typeCode, bool>
  final _loadingState = <String, bool>{}.obs;

  /// 获取字典数据（原始数据）
  Future<List<DictionaryItem>> getDictionary(
    String typeCode, {
    bool useCache = true,
  }) async {
    // 如果使用缓存且缓存中有数据，直接返回
    if (useCache && _cache.containsKey(typeCode)) {
      return _cache[typeCode]!;
    }

    _loadingState[typeCode] = true;

    try {
      // 从API加载字典数据
      final items = await _provider.getDictionaryByType(typeCode);

      // 缓存数据
      _cache[typeCode] = items;

      return items;
    } catch (e, stackTrace) {
      AppLogger.e('加载字典 $typeCode 失败: $e', error: e, stackTrace: stackTrace);
      rethrow;
    } finally {
      _loadingState[typeCode] = false;
    }
  }

  /// 获取字典选项列表（用于下拉选择）
  Future<List<DictionaryOption>> getDictionaryOptions(
    String typeCode, {
    bool useCache = true,
    String valueField = 'itemCode',
    String labelField = 'itemName',
    bool sort = true,
  }) async {
    // 如果使用缓存且缓存中有数据，直接返回
    if (useCache && _optionsCache.containsKey(typeCode)) {
      return _optionsCache[typeCode]!;
    }

    final items = await getDictionary(typeCode, useCache: useCache);

    final options = DictionaryUtils.transformToOptions(
      items,
      valueField: valueField,
      labelField: labelField,
      sort: sort,
    );

    // 缓存选项数据
    _optionsCache[typeCode] = options;

    return options;
  }

  /// 获取字典选项的 Map 格式（用于 CommonSinglePicker）
  Future<List<Map<String, dynamic>>> getDictionaryOptionsMap(
    String typeCode, {
    bool useCache = true,
    String valueField = 'itemCode',
    String labelField = 'itemName',
    bool sort = true,
  }) async {
    final options = await getDictionaryOptions(
      typeCode,
      useCache: useCache,
      valueField: valueField,
      labelField: labelField,
      sort: sort,
    );

    return DictionaryUtils.transformOptionsToMap(options);
  }

  /// 根据 itemCode 获取 itemName
  Future<String?> getDictionaryLabel(
    String typeCode,
    String itemCode, {
    bool useCache = true,
  }) async {
    final options = await getDictionaryOptions(typeCode, useCache: useCache);
    return DictionaryUtils.matchLabel(itemCode, options);
  }

  /// 根据多个 itemCode 获取 itemName（逗号分隔）
  Future<String> getDictionaryLabels(
    String typeCode,
    String itemCodes, {
    bool useCache = true,
    String separator = ',',
  }) async {
    final options = await getDictionaryOptions(typeCode, useCache: useCache);
    return DictionaryUtils.matchMultipleLabels(
      itemCodes,
      options,
      joinSeparator: separator,
    );
  }

  /// 获取加载状态
  bool isLoading(String typeCode) {
    return _loadingState[typeCode] ?? false;
  }

  /// 清除指定类型的缓存
  void clearCache(String typeCode) {
    _cache.remove(typeCode);
    _optionsCache.remove(typeCode);
  }

  /// 清除所有缓存
  void clearAllCache() {
    _cache.clear();
    _optionsCache.clear();
  }

  /// 预加载字典数据
  Future<void> preloadDictionaries(List<String> typeCodes) async {
    await Future.wait(
      typeCodes.map((typeCode) => getDictionary(typeCode)),
    );
  }

  /// 重新加载指定字典
  Future<void> reloadDictionary(String typeCode) async {
    clearCache(typeCode);
    await getDictionary(typeCode, useCache: false);
  }

  /// 重新加载所有字典
  Future<void> reloadAllDictionaries(List<String> typeCodes) async {
    clearAllCache();
    await preloadDictionaries(typeCodes);
  }
}
