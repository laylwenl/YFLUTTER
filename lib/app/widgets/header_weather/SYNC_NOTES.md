# Header Weather 组件同步说明

## 修改概述

已将Flutter项目的header_weather组件与uni项目同步，实现动态天气获取和用户名显示。

## 主要变更

### 1. 新增文件

#### `weather_provider.dart`
- 位置：`lib/app/data/providers/weather_provider.dart`
- 功能：调用后端天气接口 `/ai/weather/current`
- 返回数据：`WeatherData` 包含城市名、温度、天气描述、天气代码
- 使用 DioClient 的 parser 自动解析响应

#### `weather_repository.dart`
- 位置：`lib/app/data/repositories/weather_repository.dart`
- 功能：天气数据仓库层，封装provider调用

#### `weather_icon_util.dart`
- 位置：`lib/app/core/utils/weather_icon_util.dart`
- 功能：天气代码到Flutter图标的映射，支持图标和颜色获取

### 2. 修改的组件

#### `header_simple.dart`
- 从 `StatelessWidget` 改为 `StatefulWidget`
- 移除硬编码的天气参数，改为动态获取
- 自动从 `AuthController` 获取用户名（使用 `username` 字段）和头像
- 在 `initState` 中调用 `_fetchWeather()` 获取实时天气
- 温度显示格式：`${temperature}°C`

#### `header_with_notification.dart`
- 从 `StatelessWidget` 改为 `StatefulWidget`
- 移除硬编码的天气参数，改为动态获取
- 自动从 `AuthController` 获取用户名（使用 `username` 字段）和头像
- 在 `initState` 中调用 `_fetchWeather()` 获取实时天气
- 温度显示格式：`${temperature}°C`

## 使用方式

### 基础用法（使用默认值）
```dart
// 企业侧首页
HeaderSimple()

// 监管侧首页
HeaderWithNotification(
  notificationCount: 5,
  onNotificationTap: () => print('点击通知'),
)
```

### 自定义用法
```dart
// 指定城市
HeaderSimple(city: '北京')

// 指定用户名和头像
HeaderSimple(
  username: '张三',
  avatarUrl: 'https://example.com/avatar.jpg',
)

// 监管侧完整配置
HeaderWithNotification(
  city: '上海',
  username: '李四',
  avatarUrl: 'https://example.com/avatar.jpg',
  notificationCount: 3,
  onNotificationTap: () => _handleNotification(),
)
```

## 数据流

1. 组件初始化时，从 `AuthController` 获取当前用户信息（username、avatar）
2. 调用 `WeatherRepository.getCurrentWeather()` 获取天气数据
3. 使用 `WeatherIconUtil` 将天气代码转换为图标和颜色
4. 通过 `setState` 更新UI显示

## 后端接口

### 天气接口
- 端点：`GET /ai/weather/current`
- 参数：`location` (城市名称，默认"银川")
- 返回格式：
```json
{
  "code": 200,
  "msg": "success",
  "data": {
    "cityName": "银川",
    "temperature": "16",
    "condition": "阴",
    "conditionCode": "9",
    "lastUpdate": "2024-01-01T12:00:00"
  }
}
```

### 用户信息接口
- 端点：`GET /user/info`
- 返回：包含 `username`、`nickname`、`avatar` 等字段

## 关键修复

1. **用户名字段**：改为使用 `username` 而不是 `nickname`（与uni项目保持一致）
2. **温度显示**：确保温度数据正确传递和显示，格式为 `${temperature}°C`
3. **API响应处理**：使用 DioClient 的 parser 参数正确解析天气数据

## 注意事项

1. 组件依赖 `AuthController`，确保在使用前已初始化
2. 天气获取失败时，显示默认值（"-"）
3. 用户头像加载失败时，显示默认人物图标
4. 天气图标颜色：晴天黄色，雨雪天蓝色
5. 确保后端返回的温度字段是字符串类型（如 "16"）
