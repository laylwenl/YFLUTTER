# Header Weather 组件

首页顶部Header组件，包含天气信息和用户头像。

## 组件说明

### 1. HeaderSimple - 简单Header（不带通知图标）

用于企业侧首页，布局为：**左侧天气 + 右侧用户头像**

#### 使用示例

```dart
// 默认使用
const HeaderSimple()

// 自定义参数
HeaderSimple(
  city: '北京',
  temperature: '15°C',
  weather: '多云',
  weatherIcon: Icons.cloud,
  weatherIconColor: Colors.grey,
  username: '张三',
  avatarUrl: 'https://example.com/avatar.jpg',
)
```

#### 参数说明

- `city`: 城市名称，默认 '银川'
- `temperature`: 温度，默认 '2°C'
- `weather`: 天气状况，默认 '晴'
- `weatherIcon`: 天气图标，默认 `Icons.wb_sunny`
- `weatherIconColor`: 天气图标颜色，默认 `Color(0xFFFDB813)`
- `username`: 用户名，默认 'admin'
- `avatarUrl`: 头像URL，可选

---

### 2. HeaderWithNotification - 带通知Header

用于监管侧首页，布局为：**左侧通知铃铛 + 中间天气 + 右侧用户头像**

#### 使用示例

```dart
// 默认使用
const HeaderWithNotification()

// 自定义参数
Obx(() => HeaderWithNotification(
  notificationCount: controller.notificationCount.value,
  onNotificationTap: () {
    // 处理通知点击
  },
  city: '北京',
  temperature: '15°C',
  weather: '多云',
  username: '张三',
))
```

#### 参数说明

- `notificationCount`: 通知数量，默认 0
- `onNotificationTap`: 通知图标点击回调
- `city`: 城市名称，默认 '银川'
- `temperature`: 温度，默认 '2°C'
- `weather`: 天气状况，默认 '晴'
- `weatherIcon`: 天气图标，默认 `Icons.wb_sunny`
- `weatherIconColor`: 天气图标颜色，默认 `Color(0xFFFDB813)`
- `username`: 用户名，默认 'admin'
- `avatarUrl`: 头像URL，可选

---

## 使用位置

- **监管侧首页**: `lib/app/modules/supervision/home/views/supervision_home_view.dart`
  - 使用 `HeaderWithNotification`
  
- **企业侧首页**: `lib/app/modules/business/home/views/business_home_view.dart`
  - 使用 `HeaderSimple`

---

## 设计说明

两个组件共享相同的天气信息和用户头像样式，区别在于：

1. **HeaderSimple**: 高度150，左右布局
2. **HeaderWithNotification**: 高度120，左中右三段布局，包含通知铃铛和徽章
