# Makefile 使用指南

## 📖 简介

Makefile 是一个自动化构建工具，可以简化开发流程。本项目使用 Makefile 来管理环境切换、代码生成、打包等常见任务。

## 🚀 快速开始

### 查看所有可用命令

```bash
make help
```

### 常用命令

```bash
make dev       # 启动开发环境
make staging   # 启动测试环境
make prod      # 启动生产环境
```

## 📋 完整命令列表

### 开发命令

| 命令 | 说明 | 示例 |
|------|------|------|
| `make dev` | 启动开发环境 | `make dev` |
| `make staging` | 启动测试环境 | `make staging` |
| `make prod` | 启动生产环境（Release 模式） | `make prod` |
| `make restart` | 清理并重启开发环境 | `make restart` |

### 打包命令

| 命令 | 说明 | 输出 |
|------|------|------|
| `make build-dev` | 打包开发版本 | APK Debug |
| `make build-staging` | 打包测试版本 | APK Profile |
| `make build-prod` | 打包生产版本 | APK Release |
| `make build-ios` | 打包 iOS 版本 | iOS Release |

### 工具命令

| 命令 | 说明 |
|------|------|
| `make install` | 安装依赖 |
| `make gen` | 生成代码（默认开发环境） |
| `make clean` | 清理构建缓存 |
| `make format` | 格式化代码 |
| `make analyze` | 分析代码 |
| `make test` | 运行测试 |
| `make help` | 显示帮助信息 |

## 💡 使用示例

### 场景 1：开始开发

```bash
# 1. 克隆项目
git clone <repository>
cd food_app

# 2. 安装依赖
make install

# 3. 启动开发环境
make dev
```

### 场景 2：切换到测试环境

```bash
# 停止当前运行的应用（Ctrl+C）
# 启动测试环境
make staging
```

### 场景 3：打包生产版本

```bash
# 打包生产版本
make build-prod

# 输出文件位置：
# build/app/outputs/flutter-apk/app-release.apk
```

### 场景 4：代码出问题了

```bash
# 1. 清理缓存
make clean

# 2. 重新启动
make dev
```

### 场景 5：提交代码前

```bash
# 1. 格式化代码
make format

# 2. 分析代码
make analyze

# 3. 运行测试
make test

# 4. 提交代码
git add .
git commit -m "feat: xxx"
git push
```

## 🔧 工作原理

### 环境切换流程

```
make dev
  ↓
1. 合并配置文件
   dart scripts/merge_env.dart dev
   (env/.env + env/.env.dev → .env.temp)
  ↓
2. 生成代码
   dart run build_runner build
   (.env.temp → lib/app/core/config/env.g.dart)
  ↓
3. 运行应用
   flutter run
```

### 打包流程

```
make build-prod
  ↓
1. 合并配置文件
   dart scripts/merge_env.dart prod
  ↓
2. 生成代码
   dart run build_runner build
  ↓
3. 打包应用
   flutter build apk --release
```

## 🎯 最佳实践

### 1. 开发时

- 使用 `make dev` 启动开发环境
- 修改配置后使用 `make restart` 重启
- 遇到问题先尝试 `make clean`

### 2. 测试时

- 使用 `make staging` 启动测试环境
- 打包测试版本使用 `make build-staging`

### 3. 发布时

- 使用 `make build-prod` 打包生产版本
- 检查输出文件：`build/app/outputs/flutter-apk/app-release.apk`

### 4. 提交代码前

```bash
make format   # 格式化
make analyze  # 分析
make test     # 测试
```

## ⚠️ 注意事项

### Windows 用户

Windows 默认不支持 Makefile，有以下几种解决方案：

#### 方案 1：使用 Git Bash（推荐）

```bash
# 在 Git Bash 中运行
make dev
```

#### 方案 2：安装 Make for Windows

```bash
# 使用 Chocolatey 安装
choco install make

# 使用 Scoop 安装
scoop install make
```

#### 方案 3：手动运行命令

```bash
# 开发环境
dart scripts/merge_env.dart dev
dart run build_runner build --define=envied_generator:envied=path=.env.temp --delete-conflicting-outputs
flutter run

# 打包生产版本
dart scripts/merge_env.dart prod
dart run build_runner build --define=envied_generator:envied=path=.env.temp --delete-conflicting-outputs
flutter build apk --release
```

### macOS/Linux 用户

直接使用即可，无需额外配置。

## 🐛 常见问题

### Q: 报错 "make: command not found"
A: 
- macOS: `brew install make`
- Linux: `sudo apt-get install make`
- Windows: 使用 Git Bash 或安装 Make for Windows

### Q: 报错 "找不到 .env.temp"
A: 这是正常的，Makefile 会自动生成。如果还是报错，手动运行：
```bash
dart scripts/merge_env.dart dev
```

### Q: 修改配置后没有生效
A: 重新运行对应的环境命令：
```bash
make dev
```

### Q: 如何查看 Makefile 的详细执行过程？
A: 移除命令前的 `@` 符号，或者查看 Makefile 源码

## 📚 扩展阅读

- [Makefile 官方文档](https://www.gnu.org/software/make/manual/)
- [环境配置说明](../env/README.md)
- [envied 使用指南](../ENVIED_SETUP_COMPLETE.md)

## 🎓 自定义命令

你可以在 Makefile 中添加自己的命令：

```makefile
# 添加到 Makefile
my-command:
	@echo "执行自定义命令"
	@flutter doctor
```

然后运行：
```bash
make my-command
```

---

**Happy Coding! 🎉**
