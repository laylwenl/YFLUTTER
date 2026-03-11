import '../../../core/network/dio_client.dart';
import '../models/dictionary_model.dart';

/// 字典相关 API
class DictionaryProvider {
  final DioClient _client = DioClient.instance;

  /// 获取字典数据
  /// @param typeCode 字典类型代码
  /// @returns 字典项数组
  Future<List<DictionaryItem>> getDictionaryByType(String typeCode) async {
    return await _client.get<List<DictionaryItem>>(
      '/system/dictionary/type',
      queryParameters: {'typeCode': typeCode},
      parser: (data) {
        if (data is List) {
          return data.map((item) => DictionaryItem.fromJson(item as Map<String, dynamic>)).toList();
        }
        throw Exception('Invalid dictionary response: expected List but got ${data.runtimeType}');
      },
    );
  }
}
