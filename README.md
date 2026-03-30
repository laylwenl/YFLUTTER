# 智慧食安 - Flutter 食品安全监管系统

这是一个基于 Flutter + GetX + Dio + Bruno UI 的食品安全监管系统，支持监管侧和企业侧双端。

[![Flutter CI](https://github.com/yourusername/food_app/workflows/Flutter%20CI/badge.svg)](https://github.com/yourusername/food_app/actions)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

## 🎯 功能特性

### 基础功能
- ✅ 用户登录/注册
- ✅ Token 管理
- ✅ 网络请求封装（Dio）
- ✅ 状态管理（GetX）
- ✅ 本地存储（SharedPreferences）
- ✅ 屏幕适配（flutter_screenutil）
- ✅ Bruno UI 组件库

### 🆕 实时执法功能
- ✅ 📷 实时相机预览
- ✅ 📸 拍照功能
- ✅ 🎥 录像功能
- ✅ 🎤 录音功能（UI完成）
- ✅ 📍 GPS定位和显示
- ✅ 🔄 前后摄像头切换
- ✅ 💧 水印信息叠加
- ✅ 🔐 完整的权限管理

## 🚀 快速开始

### 1. 安装依赖
```bash
flutter pub get
```

### 2. 运行应用
```bash
flutter run
```

### 3. 体验实时执法
1. 登录监管侧账号
2. 点击"执法仪" → "实时执法"
3. 授予相机、麦克风、定位权限
4. 开始使用拍照、录像等功能

## 📚 文档

### 快速开始
- [快速启动指南](docs/QUICK_START_REALTIME_ENFORCEMENT.md) - 实时执法功能快速上手
- [快速诊断](docs/QUICK_DIAGNOSIS.md) - 遇到问题？快速诊断指南

### 功能文档
- [功能实现总结](FINAL_IMPLEMENTATION_SUMMARY.md) - 已完成功能总结
- [实现方案](docs/FLUTTER_IMPLEMENTATION_PLAN.md) - 详细技术实现方案
- [功能分析](docs/ENFORCEMENT_DEVICE_FEATURES.md) - 原始功能分析

### 测试和故障排查
- [测试指南](docs/TESTING_GUIDE.md) - 完整的功能测试指南
- [故障排查](docs/TROUBLESHOOTING.md) - 常见问题解决方案
- [Loading修复](docs/LOADING_FIX_SUMMARY.md) - Loading问题修复说明

## ⚠️ 重要提示

### 关于Loading问题
如果进入实时执法页面后一直显示loading：

1. **必须使用真机测试** - 模拟器不支持相机和GPS
2. **检查权限** - 确保授予了相机、麦克风、定位权限
3. **查看日志** - 控制台会显示详细的初始化步骤
4. **参考文档** - 查看 [快速诊断](docs/QUICK_DIAGNOSIS.md)

最新版本已添加：
- ✅ 所有操作的超时机制（最多10秒）
- ✅ 即使相机失败也能显示界面
- ✅ 详细的日志输出
- ✅ 相机状态指示器
- ✅ 友好的错误提示

## 项目结构

```
lib/
├── app/
│   ├── controllers/          # 全局控制器
│   │   └── auth_controller.dart
│   ├── core/                 # 核心功能
│   │   ├── config/          # 配置
│   │   ├── constants/       # 常量
│   │   ├── middleware/      # 中间件
│   │   ├── network/         # 网络层
│   │   ├── services/        # 服务
│   │   ├── theme/           # 主题
│   │   └── utils/           # 工具类
│   ├── data/                # 数据层
│   │   ├── models/          # 数据模型
│   │   ├── providers/       # 数据提供者
│   │   └── repositories/    # 数据仓库
│   ├── modules/             # 功能模块
│   │   ├── login/           # 登录模块
│   │   └── register/        # 注册模块
│   └── routes/              # 路由配置
│       ├── app_pages.dart
│       └── app_routes.dart
└── main.dart
```

## API 配置

默认 API 地址：`http://192.168.2.14:8080/api`

可在 `lib/app/core/config/env_config.dart` 中修改。

### 接口说明

- 登录接口：`POST /auth/login`
- 注册接口：`POST /auth/register`
- 用户信息：`GET /user/info`

### 响应格式

```json
{
  "code": 200,
  "message": "操作成功",
  "data": {}
}
```

## 快速开始

### 1. 安装依赖

```bash
flutter pub get
```

### 2. 运行项目

```bash
flutter run
```

### 3. 测试账号

请联系后端获取测试账号。

## 技术栈

### 核心框架
- Flutter SDK: ^3.12.0
- GetX: ^4.7.3 - 状态管理和路由
- Dio: ^5.4.0 - 网络请求
- Bruno: ^3.4.3 - UI 组件库

### 开发工具
- Freezed: ^2.5.0 - 不可变数据类生成
- json_serializable: ^6.8.0 - JSON 序列化
- get_it: ^7.7.0 - 依赖注入
- injectable: ^2.4.0 - 自动依赖注入

### 调试工具
- Talker: ^4.1.2 - 日志系统
- FConsole: ^2.6.3 - 调试面板
- pretty_dio_logger: ^1.4.0 - 网络日志

### 其他
- flutter_screenutil: ^5.9.0 - 屏幕适配
- shared_preferences: ^2.2.2 - 本地存储
- cached_network_image: ^3.3.1 - 图片缓存

## 开发说明

### 添加新页面

1. 在 `lib/app/modules/` 下创建新模块
2. 在 `lib/app/routes/app_routes.dart` 中添加路由常量
3. 在 `lib/app/routes/app_pages.dart` 中配置路由

### 网络请求

使用 `AuthRepository` 进行网络请求：

```dart
final repository = AuthRepository();
final result = await repository.login(loginForm);
```

### 状态管理

使用 GetX 进行状态管理：

```dart
final authController = Get.find<AuthController>();
authController.login(username: 'xxx', password: 'xxx');
```

## 注意事项

- Token 格式：`JW {token}`
- 成功状态码：`code: 200`
- 登录成功后会自动保存 Token 和用户信息
- 退出登录会清除所有本地数据

## 📖 文档

- [开发指南](docs/开发指南.md) - 详细的开发教程和常用命令
- [架构文档](docs/架构文档.md) - 项目架构说明
- [编码规范](docs/编码规范.md) - 代码规范和最佳实践
- [贡献指南](docs/贡献指南.md) - 如何参与项目开发
- [优化清单](docs/优化清单.md) - 项目优化进度追踪
- [Makefile使用指南](docs/Makefile使用指南.md) - 构建命令说明

## 🤝 贡献

欢迎贡献代码！请查看 [贡献指南](docs/贡献指南.md)。

## 📝 License

MIT

## 👥 维护者

- [@yourusername](https://github.com/yourusername)

## 🙏 致谢

感谢所有为这个项目做出贡献的开发者！
