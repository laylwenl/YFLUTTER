import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';

import 'injection.config.dart';

/// 全局服务定位器实例
final GetIt getIt = GetIt.instance;

/// 初始化依赖注入
///
/// 在 main() 中调用，完成所有服务的注册
///
/// 示例：
/// ```dart
/// void main() async {
///   WidgetsFlutterBinding.ensureInitialized();
///   await configureDependencies();
///   runApp(MyApp());
/// }
/// ```
@InjectableInit(initializerName: 'init', preferRelativeImports: true, asExtension: true)
Future<void> configureDependencies({String? environment}) async =>
    getIt.init(environment: environment);

/// 便捷方法：从容器中获取服务实例
///
/// 示例：
/// ```dart
/// final storage = inject<StorageService>();
/// ```
T inject<T extends Object>({String? instanceName}) => getIt<T>(instanceName: instanceName);

/// 便捷方法：异步获取服务实例
Future<T> injectAsync<T extends Object>({String? instanceName}) =>
    getIt.getAsync<T>(instanceName: instanceName);

/// 环境常量
abstract class Env {
  static const dev = 'dev';
  static const test = 'test';
  static const prod = 'prod';
}
