import '../../core/network/dio_client.dart';

/// 天气数据模型
class WeatherData {

  WeatherData({
    required this.cityName,
    required this.temperature,
    required this.condition,
    required this.conditionCode,
    required this.lastUpdate,
  });

  factory WeatherData.fromJson(Map<String, dynamic> json) {
    return WeatherData(
      cityName: json['cityName'] ?? '',
      temperature: json['temperature'] ?? '',
      condition: json['condition'] ?? '',
      conditionCode: json['conditionCode'] ?? '',
      lastUpdate: json['lastUpdate'] ?? '',
    );
  }
  final String cityName;
  final String temperature;
  final String condition;
  final String conditionCode;
  final String lastUpdate;
}

class WeatherProvider {
  final DioClient _dioClient = DioClient.instance;

  /// 获取当前天气
  /// @param location 城市名称，默认银川
  Future<WeatherData> getCurrentWeather({String location = '银川'}) async {
    return await _dioClient.get<WeatherData>(
      '/ai/weather/current',
      queryParameters: {'location': location},
      parser: (data) => WeatherData.fromJson(data as Map<String, dynamic>),
    );
  }
}
