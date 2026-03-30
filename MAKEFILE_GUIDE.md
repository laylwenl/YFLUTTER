# 📦 项目命令使用指南

类似前端项目的 `pnpm run dev`，本项目使用 `make` 命令来管理开发流程。

---

## 🚀 快速开始

```bash
# 查看所有可用命令
make help

# 启动开发模式（最常用）
make dev

# 查看日志（过滤系统噪音）
make logs
```

---

## 📦 打包类型说明

### 🟢 生产包（Release）- 无 FConsole
用于正式发布，代码优化、体积小、性能好

```bash
make build         # 完整打包（清理缓存 + 所有架构）
make quick-build   # 快速打包（不清理缓存，仅ARM64）
```

**特点：**
- ✅ 代码优化和混淆
- ✅ 体积最小
- ✅ 性能最佳
- ❌ 无调试工具
- ❌ 无 FConsole 调试面板

### 🟡 测试包（Profile）- 有 FConsole ⭐
用于内部测试，包含调试工具但性能接近生产

```bash
make build-test    # 推荐用于测试
```

**特点：**
- ✅ 性能接近生产包
- ✅ 包含 FConsole 调试面板
- ✅ 可查看网络请求
- ✅ 可查看日志
- ⚠️ 体积略大

### 🔴 调试包（Debug）- 有 FConsole
用于开发调试，包含完整调试信息

```bash
make build-debug   # 开发调试用
make dev           # 直接运行（不打包）
```

**特点：**
- ✅ 完整调试信息
- ✅ 支持热重载
- ✅ 包含 FConsole
- ❌ 体积最大
- ❌ 性能较差

---

## 📋 常用命令

### 开发相关
```bash
make dev           # 启动开发模式（类似 pnpm run dev）
make restart       # 完全重启（clean + pub get + run）
make logs          # 查看日志（已过滤华为系统噪音）
make logs-app      # 仅查看应用日志（AppLogger）
make logs-error    # 仅查看错误日志
```

### 打包相关
```bash
make build         # 生产包（Release，无FConsole）
make build-test    # 测试包（Profile，有FConsole）⭐
make build-debug   # 调试包（Debug，有FConsole）
make quick-build   # 快速生产包
make install       # 安装到设备
```

### 测试相关
```bash
make test          # 运行单元测试
make test-intercom # 对讲功能测试
make analyze       # 代码分析
```

### 工具命令
```bash
make clean         # 清理构建缓存
make deps          # 获取/更新依赖
make devices       # 列出可用设备
```

---

## 🎯 使用场景

### 场景1：日常开发
```bash
# 启动开发
make dev

# 另开一个终端查看日志
make logs
```

### 场景2：给测试人员打包（推荐）
```bash
# 打测试包（有FConsole调试工具）
make build-test

# 安装到设备
adb install build/app/outputs/flutter-apk/app-arm64-v8a-profile.apk
```

### 场景3：正式发布
```bash
# 打生产包（无FConsole）
make build

# 生成的APK在 release_apk/ 目录
```

### 场景4：遇到问题需要完全重启
```bash
# 清理 + 重新获取依赖 + 运行
make restart
```

---

## 🔍 FConsole 功能说明

FConsole 是一个强大的移动端调试工具，只在测试包中启用。

### 功能特性
- 📡 网络请求监控（查看所有API请求和响应）
- 📋 日志查看（AppLogger输出）
- 📊 系统信息（设备信息、内存、CPU等）
- 🎯 可拖拽悬浮窗

### 使用方式
1. 安装测试包（`make build-test`）
2. 打开应用，会看到右下角的悬浮按钮
3. 点击悬浮按钮打开调试面板
4. 切换不同标签查看网络、日志、系统信息

### 为什么生产包不包含？
- 减小APK体积
- 提升性能
- 避免用户看到调试信息
- 符合应用商店规范

---

## ⚙️ 技术实现

### 条件编译
使用 Flutter 的 `kDebugMode` 和 `kProfileMode` 常量：

```dart
// main.dart
if (kDebugMode || kProfileMode) {
  // 测试包：启用 FConsole
  runAppWithFConsole(...);
} else {
  // 生产包：不启用 FConsole
  runApp(...);
}
```

### 构建模式对应关系
| 命令 | 构建模式 | FConsole | 用途 |
|------|---------|----------|------|
| `make dev` | Debug | ✅ | 开发运行 |
| `make build-debug` | Debug | ✅ | 调试包 |
| `make build-test` | Profile | ✅ | 测试包 ⭐ |
| `make build` | Release | ❌ | 生产包 |
| `make quick-build` | Release | ❌ | 快速生产包 |

---

## 💡 推荐工作流

### 开发阶段
```bash
make dev          # 启动开发
# 修改代码，保存自动热重载
# 按 r 热重载，按 R 热重启
```

### 测试阶段
```bash
make build-test   # 打测试包
make install      # 安装到测试设备
make logs         # 查看运行日志
```

### 发布阶段
```bash
# 1. 更新版本号（pubspec.yaml）
# 2. 打生产包
make build
# 3. 测试生产包
# 4. 发布到应用商店
```

---

## 📞 常见问题

### Q: 如何切换打包类型？
A: 使用不同的命令即可，无需修改代码：
- 测试包：`make build-test`
- 生产包：`make build`

### Q: 如何验证FConsole是否生效？
A: 安装测试包后，打开应用，右下角会有悬浮按钮。生产包则没有。

### Q: 日志太多怎么办？
A: 使用 `make logs` 会自动过滤华为系统的噪音日志。

### Q: 如何查看网络请求？
A: 安装测试包，打开FConsole面板，切换到"网络"标签。

---

**祝开发顺利！** 🎉
