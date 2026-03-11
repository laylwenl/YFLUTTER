// 字典模块统一导出
// 
// 使用方式：
// ```dart
// import 'package:cloud_coding_archiving/app/modules/dictionary/index.dart';
// 
// 使用字典控制器
// final dictController = Get.find<DictionaryController>();
// final options = await dictController.getDictionaryOptionsMap('FOOD_CATEGORY');
// ```

export 'controllers/dictionary_controller.dart';
export 'models/dictionary_model.dart';
export 'providers/dictionary_provider.dart';
export 'utils/dictionary_utils.dart';
export 'dictionary_types.dart';
