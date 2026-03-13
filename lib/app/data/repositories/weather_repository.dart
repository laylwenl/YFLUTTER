import '../providers/weather_provider.dart';

class WeatherRepository {
  final WeatherProvider _provider = WeatherProvider();

  /// 获取当前天气
  Future<WeatherData> getCurrentWeather({String location = '银川'}) async {
    return await _provider.getCurrentWeather(location: location);
  }
}
