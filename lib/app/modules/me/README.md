# 我的页面模块

## 功能说明

与 uni-app 项目 `food-sentry-app` 的"我的"页面保持一致，包含以下功能：

### 1. 个人信息展示
- 用户头像
- 用户名
- 昵称/角色信息

### 2. 关怀模式
- 开关控制
- 状态持久化存储
- 与 AppController 联动

### 3. 功能菜单
- 修改密码：跳转到修改密码页面
- 软件版本：查看当前版本信息，检查更新
- 企业二维码：展示企业二维码（待开发）
- APP 二维码：展示 APP 下载二维码
- 退出登录：清除登录状态，返回登录页

## 文件结构

```
me/
├── bindings/
│   ├── me_binding.dart                    # 我的页面依赖绑定
│   └── change_password_binding.dart       # 修改密码页面依赖绑定
├── controllers/
│   ├── me_controller.dart                 # 我的页面控制器
│   └── change_password_controller.dart    # 修改密码控制器
├── views/
│   ├── me_view.dart                       # 我的页面视图
│   └── change_password_view.dart          # 修改密码视图
└── README.md
```

## 路由配置

```dart
// 我的页面
Routes.ME = '/me'

// 修改密码
Routes.CHANGE_PASSWORD = '/me/change-password'
```

## 使用方式

### 跳转到我的页面
```dart
Get.toNamed(Routes.ME);
```

### 跳转到修改密码页面
```dart
Get.toNamed(Routes.CHANGE_PASSWORD);
```

## 依赖的控制器

- `AuthController`: 用户认证和登录状态管理
- `AppController`: 应用全局状态管理（关怀模式等）

## API 接口

### 获取应用信息
```dart
GET /system/app-info/latest
参数：
  - appCode: 应用代码（默认：smart_food_safety_wisdom）
  - platform: 平台（默认：1）
```

### 修改密码
```dart
PUT /user/password/change
参数：
  - oldPassword: 旧密码
  - newPassword: 新密码
```

## 关怀模式说明

关怀模式是一个全局开关，用于：
- 调整字体大小
- 优化界面显示
- 提升老年用户体验

状态存储在 `AppController` 中，通过 `StorageService` 持久化。

## 注意事项

1. 修改密码成功后会自动退出登录
2. 退出登录前会弹出确认对话框
3. 头像加载失败时显示默认头像
4. 版本检查和二维码功能需要后端接口支持
