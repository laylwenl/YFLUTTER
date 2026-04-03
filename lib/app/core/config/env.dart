import 'package:envied/envied.dart';

part 'env.g.dart';

@Envied(path: '.env')
abstract class Env {
  @EnviedField(varName: 'API_BASE_URL', defaultValue: 'https://api.example.com')
  static const String apiBaseUrl = _Env.apiBaseUrl;

  @EnviedField(varName: 'DEBUG_LOGGING', defaultValue: true)
  static const bool debugLogging = _Env.debugLogging;
}
