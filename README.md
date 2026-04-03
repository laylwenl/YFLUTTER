# YFlutter — 企业级 Flutter 基础架构

一个轻量、规范、基于 **Riverpod + GoRouter** 的 Flutter 工程脚手架。提供完整的基础架构，包括网络层、状态管理、路由、主题、国际化等核心功能。

## � Y-Design 组件库

YFlutter 内置了完整的 Y-Design 组件库，包含 40+ 个常用组件，覆盖基础、布局、导航、数据录入、反馈、数据展示等多个类别。所有组件都支持深色模式，并遵循统一的设计规范。

### 组件分类

**基础组件**
- YButton - 按钮
- YIcon - 图标
- YText - 文本
- YLink - 链接

**布局组件**
- YSpace - 间距
- YDivider - 分割线
- YGrid (YRow/YCol) - 栅格布局
- YCard - 卡片
- YCell - 单元格
- YCollapse - 折叠面板
- YAffix - 固钉

**导航组件**
- YAppBar - 应用栏
- YTabBar - 底部标签栏
- YTabs - 标签页
- YSteps - 步骤条
- YBreadcrumb - 面包屑导航
- YMenu - 菜单
- YDrawer - 抽屉
- YPagination - 分页器
- YBackTop - 回到顶部

**数据录入**
- YInput - 输入框
- YTextarea - 多行文本输入
- YInputNumber - 数字输入
- YCheckbox - 复选框
- YRadio - 单选框
- YSwitch - 开关
- YSlider - 滑块
- YRate - 评分
- YSelect - 选择器
- YCascader - 级联选择
- YPicker - 选择器
- YDatePicker - 日期选择
- YCalendarPicker - 日历选择
- YSearchBar - 搜索框
- YStepper - 步进器
- YForm - 表单

**反馈组件**
- YToast - 轻提示
- YLoading - 加载
- YDialog - 对话框
- YAlert - 警告提示
- YNotification - 通知
- YPopup - 弹出层
- YPopupMenu - 弹出菜单
- YResult - 结果页
- YSkeleton - 骨架屏
- YFab - 浮动操作按钮

**数据展示**
- YTag - 标签
- YBadge - 徽章
- YAvatar - 头像
- YEmptyState - 空状态
- YListView - 列表
- YSwipeCell - 滑动单元格
- YNetworkImage - 网络图片
- YImagePreview - 图片预览
- YGalleryPreview - 图片画廊
- YCharts (YLineChart/YBarChart/YPieChart) - 图表
- YCircularLoading - 环形加载
- YSectionTitle - 区块标题

详细的组件文档请查看 [lib/app/widgets/README.md](lib/app/widgets/README.md)。

## 🎯 核心特性

- ✅ **Riverpod 3.0** — 编译时安全、高性能的状态管理方案
- ✅ **GoRouter 声明式路由** — 强大的路由系统，内置鉴权拦截器
- ✅ **Y-Design 组件库** — 50+ 个开箱即用的 UI 组件，支持深色模式
- ✅ **双 Token 认证** — 自动续签逻辑已集成至 Provider 与拦截器
- ✅ **Dio 高性能网络层** — 专业级 Dio 封装，含重试及统一异常解析
- ✅ **Freezed 数据模型** — 强类型安全，JSON 序列化全自动生成
- ✅ **完整的主题系统** — 支持亮色/暗色主题切换
- ✅ **国际化支持** — 内置中英文支持，易于扩展

## 🚀 快速开始

```bash
# 1. 安装依赖
flutter pub get

# 2. 生成代码（Freezed / json_serializable / Riverpod）
dart run build_runner build --delete-conflicting-outputs

# 3. 运行（开发环境，含 FConsole 调试面板）
flutter run -t lib/main_dev.dart

# 4. 运行（正式环境）
flutter run -t lib/main.dart
```

也可以使用 `make` 命令（见 [Makefile](Makefile)）：

```bash
make dev      # 开发环境启动
make generate # 代码生成
make test     # 运行测试
make analyze  # 代码分析
make format   # 格式化代码
```

## 📁 目录结构

```text
lib/
├── app/
│   ├── core/              # 核心基座（网络、存储、主题、工具类、路由）
│   ├── data/              # 数据层（Models / Providers / Repositories）
│   ├── modules/           # 业务功能模块（auth 示例、home 示例）
│   ├── providers/         # Riverpod Providers
│   ├── services/          # 服务层（权限管理等）
│   └── widgets/           # 全局通用 UI 组件
├── main.dart              # 正式环境入口
└── main_dev.dart          # 开发环境入口（含 FConsole）
```

## 🛠 技术栈

| 分类 | 库 | 版本 |
|------|------|------|
| 核心框架 | Flutter SDK | ^3.3.0 |
| 状态管理 | flutter_riverpod | ^2.5.1 |
| 路由 | go_router | ^13.2.0 |
| 网络请求 | dio | ^5.4.0 |
| 本地存储 | shared_preferences | ^2.2.2 |
| 数据模型 | freezed + json_serializable | ^2.5.0 / ^6.8.0 |
| 图片缓存 | cached_network_image | ^3.3.1 |
| 下拉刷新 | easy_refresh | ^3.5.0 |
| 日志 | talker_flutter | 4.1.2 |
| 代码生成 | build_runner | ^2.4.0 |
| 测试 | mockito + integration_test | ^5.4.4 |

## 📝 核心功能

### 网络层
- 基于 Dio 的网络请求封装
- 自动 Token 刷新机制
- 统一错误处理
- 请求/响应拦截器
- 日志记录

### 状态管理
- Riverpod Provider 架构
- 代码生成支持
- 类型安全
- 易于测试

### 路由系统
- GoRouter 声明式路由
- 路由守卫
- 深度链接支持
- 页面转场动画

### UI 组件
- YAppBar - 统一应用栏
- YButton - 按钮组件
- YCard - 卡片组件
- YListView - 列表组件
- YLoading - 加载组件
- YEmptyState - 空状态组件
- YAlert - 警告提示组件
- YDialog - 对话框组件
- YToast - 轻提示组件
- YNotification - 通知组件
- YInput - 输入框组件
- YTextarea - 多行文本输入组件
- YCheckbox - 复选框组件
- YRadio - 单选框组件
- YSwitch - 开关组件
- YSelect - 选择器组件
- YCascader - 级联选择组件
- YDatePicker - 日期选择器
- YSlider - 滑块组件
- YRate - 评分组件
- YTabs - 标签页组件
- YSteps - 步骤条组件
- YBreadcrumb - 面包屑导航组件
- YTag - 标签组件
- YBadge - 徽章组件
- YAvatar - 头像组件
- YDivider - 分割线组件
- YSpace - 间距组件
- YGrid - 栅格布局组件
- YCollapse - 折叠面板组件
- YDrawer - 抽屉组件
- YMenu - 菜单组件
- YPopup - 弹出层组件
- YSwipeCell - 滑动单元格组件
- YFab - 浮动操作按钮
- YResult - 结果页组件
- YSkeleton - 骨架屏组件
- 更多组件持续添加...

## 🎨 自定义配置

### 修改包名
1. 更新 `pubspec.yaml` 中的 `name`
2. 更新 `android/app/build.gradle.kts` 中的 `applicationId` 和 `namespace`
3. 更新所有 import 语句中的包名

### 配置环境变量
在 `lib/app/core/config/env.dart` 目录下配置不同环境的变量（使用 `Env.apiBaseUrl` 访问）。

### 自定义主题
在 `lib/app/core/theme/app_theme.dart` 中修改主题配置。

## 📝 License

MIT — 你可以自由使用、修改和商业化本模板。
