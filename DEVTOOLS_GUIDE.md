# Flutter DevTools 使用指南

## 快速启动

### 方法 1：运行应用时自动打开
```bash
flutter run
```
终端会显示类似信息：
```
An Observatory debugger and profiler on iPhone 14 is available at: http://127.0.0.1:xxxxx/
The Flutter DevTools debugger and profiler on iPhone 14 is available at: http://127.0.0.1:9100/
```
点击 DevTools 链接即可在浏览器中打开。

### 方法 2：指定端口运行
```bash
flutter run --observatory-port=9100
```

### 方法 3：单独启动 DevTools
```bash
# 首次使用需要激活
flutter pub global activate devtools

# 启动 DevTools 服务器
flutter pub global run devtools
```
然后在浏览器访问显示的地址（通常是 http://localhost:9100）

## 主要功能模块详解

### 1. Inspector（检查器）- Widget 树调试

**用途：**
- 查看完整的 widget 树结构
- 实时检查 widget 属性
- 调试布局问题（溢出、对齐等）
- 查看 widget 的渲染边界

**常用功能：**
- **Select Widget Mode**：点击应用界面直接定位到对应 widget
- **Show Guidelines**：显示布局辅助线
- **Show Baselines**：显示文本基线
- **Highlight Repaints**：高亮重绘区域（性能优化）
- **Highlight Oversized Images**：标记过大的图片资源

**使用场景：**
```dart
// 当你的布局出现问题时，用 Inspector 查看：
// - Container 的实际尺寸
// - Padding/Margin 的具体数值
// - Flex 布局的空间分配
```

### 2. Performance（性能分析）

**用途：**
- 监控应用帧率（FPS）
- 分析 UI 线程和 GPU 线程性能
- 识别卡顿原因
- 查看 Timeline 事件

**关键指标：**
- **Frame Rendering Time**：每帧渲染时间应 < 16ms（60fps）
- **UI Thread**：Dart 代码执行
- **Raster Thread**：GPU 渲染

**使用技巧：**
```bash
# 以 profile 模式运行（性能分析必须用此模式）
flutter run --profile

# 或 release 模式
flutter run --release
```

**注意：** Debug 模式下的性能数据不准确，必须用 Profile 或 Release 模式。

### 3. Memory（内存分析）

**用途：**
- 监控内存使用趋势
- 检测内存泄漏
- 查看对象实例数量
- 分析内存快照

**常用操作：**
1. **Memory Chart**：实时查看内存使用曲线
2. **Snapshot**：拍摄内存快照对比
3. **Diff**：对比两个快照找出泄漏对象
4. **Filter**：按类名过滤对象

**检测内存泄漏步骤：**
1. 拍摄初始快照
2. 执行操作（如打开/关闭页面）
3. 触发 GC（点击垃圾桶图标）
4. 拍摄第二个快照
5. 对比差异，查看是否有对象未释放

### 4. Network（网络监控）

**用途：**
- 监控所有 HTTP/HTTPS 请求
- 查看请求头、响应体
- 分析请求耗时
- 调试 API 问题

**配合你的项目：**
你已经安装了 `talker_dio_logger`，它会自动将 Dio 请求发送到 DevTools。

确保你的 Dio 配置中启用了日志拦截器：
```dart
// 在你的 Dio 配置中
dio.interceptors.add(
  TalkerDioLogger(
    settings: const TalkerDioLoggerSettings(
      printRequestHeaders: true,
      printResponseHeaders: true,
      printResponseMessage: true,
    ),
  ),
);
```

### 5. Logging（日志查看）

**用途：**
- 查看所有 print() 输出
- 查看 debugPrint() 日志
- 过滤和搜索日志
- 查看错误堆栈

**配合你的项目：**
你使用了 `talker_flutter` 和 `logger`，它们的日志会显示在这里。

### 6. App Size（应用大小分析）

**用途：**
- 分析 APK/IPA 大小
- 查看各个包的占用空间
- 优化应用体积

**使用方法：**
```bash
# 构建并分析 Android 应用大小
flutter build apk --analyze-size

# 构建并分析 iOS 应用大小
flutter build ios --analyze-size
```

## 实用命令集合

```bash
# 1. 运行应用并打开 DevTools
flutter run

# 2. Profile 模式运行（性能分析）
flutter run --profile

# 3. 查看已连接的设备
flutter devices

# 4. 热重载（应用运行时按 'r'）
# 热重启（应用运行时按 'R'）

# 5. 清理并重新构建
flutter clean && flutter pub get && flutter run

# 6. 查看 DevTools 版本
flutter pub global list
```

## 调试技巧

### 使用断点调试
在 VS Code 中：
1. 在代码行号左侧点击设置断点
2. 按 F5 或点击 "Run and Debug"
3. 应用会在断点处暂停
4. 使用 DevTools Inspector 配合查看状态

### 性能优化检查清单
- [ ] 使用 Performance 查看是否有掉帧
- [ ] 使用 Inspector 的 "Highlight Repaints" 检查不必要的重绘
- [ ] 使用 Memory 检查是否有内存泄漏
- [ ] 使用 Network 检查 API 请求是否过多或过慢

### 常见问题排查

**问题 1：DevTools 无法连接**
```bash
# 重启 Flutter 应用
flutter run --observatory-port=9100
```

**问题 2：性能数据不准确**
```bash
# 确保使用 profile 模式
flutter run --profile
```

**问题 3：网络请求看不到**
- 检查 Dio 是否配置了 TalkerDioLogger 拦截器
- 确保使用的是 Dio 实例而不是原生 HTTP

## 针对你的项目的特殊配置

### 配合 fconsole 使用
你的项目使用了 `fconsole` 调试面板，它提供了：
- 可拖拽的悬浮调试窗口
- 实时日志查看
- 网络请求追踪

fconsole 和 DevTools 可以同时使用，互为补充：
- **fconsole**：在设备上实时查看日志和网络请求
- **DevTools**：在电脑上深度分析性能和内存

### 配合 Talker 日志系统
你的项目使用了 `talker_flutter`，所有日志会同时显示在：
1. DevTools 的 Logging 标签
2. fconsole 的日志面板
3. IDE 的 Debug Console

## 下一步

现在你可以：
1. 运行 `flutter run` 启动应用
2. 点击终端显示的 DevTools 链接
3. 开始使用各个功能模块

需要我帮你配置具体的调试功能或解决特定问题吗？
