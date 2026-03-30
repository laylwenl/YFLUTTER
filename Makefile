.PHONY: dev logs restart build quick-build test analyze clean deps devices install logs-all logs-error logs-app test-intercom convert-videos build-debug hot-reload hot-restart help

# 默认目标 - 显示帮助
.DEFAULT_GOAL := help

# ========================================
# 开发命令
# ========================================

## dev: 启动开发模式（类似 pnpm run dev）
dev:
	@echo "🚀 启动开发模式..."
	@echo "📊 应用启动后，在终端按 'v' 键打开 DevTools"
	@echo "💡 或手动访问终端显示的 DevTools URL"
	flutter run

## dev-profile: 启动性能分析模式（Profile + DevTools）
dev-profile:
	@echo "🚀 启动性能分析模式（Profile）..."
	@echo "📊 应用启动后，在终端按 'v' 键打开 DevTools"
	@echo "💡 此模式用于准确的性能分析"
	flutter run --profile

## restart: 完全重启（clean + pub get + run）
restart:
	@echo "🔄 完全重启项目..."
	@echo "1️⃣ 清理构建缓存..."
	flutter clean
	@echo "2️⃣ 获取依赖..."
	flutter pub get
	@echo "3️⃣ 启动应用..."
	@echo "📊 应用启动后，在终端按 'v' 键打开 DevTools"
	flutter run

## hot-reload: 热重载（在运行中的应用按 r 键）
hot-reload:
	@echo "💡 提示: 在运行中的终端按 'r' 键进行热重载"
	@echo "💡 或者保存文件会自动触发热重载"

## hot-restart: 热重启（在运行中的应用按 R 键）
hot-restart:
	@echo "💡 提示: 在运行中的终端按 'R' 键进行热重启"

# ========================================
# 日志命令
# ========================================

## logs: 查看Flutter日志（过滤华为原生噪音）
logs:
	@echo "📋 查看应用日志（已过滤系统噪音）..."
	@echo "💡 按 Ctrl+C 停止"
	@adb logcat | grep -v "HwDragEnhancementImpl\|WebViewDragEnhancement\|HiTouch_PressGestureDetector"

## logs-all: 查看所有日志（不过滤）
logs-all:
	@echo "📋 查看所有日志..."
	@echo "💡 按 Ctrl+C 停止"
	@adb logcat

## logs-error: 仅查看错误日志
logs-error:
	@echo "❌ 查看错误日志..."
	@echo "💡 按 Ctrl+C 停止"
	@adb logcat *:E

## logs-app: 仅查看应用日志（AppLogger输出）
logs-app:
	@echo "📱 查看应用日志..."
	@echo "💡 按 Ctrl+C 停止"
	@adb logcat | grep -E "flutter|AppLogger"

# ========================================
# 构建命令
# ========================================

## build: 生产包（Release版本，无FConsole，所有架构）
build:
	@echo "🔨 开始打包生产版本（Release，无FConsole）..."
	@bash scripts/build/build_apk.sh

## quick-build: 快速生产包（Release版本，无FConsole，不清理缓存）
quick-build:
	@echo "⚡ 快速打包生产版本（Release，无FConsole）..."
	@bash scripts/build/quick_build.sh

## build-test: 测试包（Profile版本，有FConsole）
build-test:
	@echo "🔨 构建测试包（Profile，有FConsole）..."
	flutter build apk --profile --split-per-abi
	@echo "✅ Profile APK 已生成: build/app/outputs/flutter-apk/"
	@ls -lh build/app/outputs/flutter-apk/*.apk | awk '{printf "   %s  %s\n", $$5, $$9}'

## build-debug: 调试包（Debug版本，有FConsole）
build-debug:
	@echo "🔨 构建调试包（Debug，有FConsole）..."
	flutter build apk --debug
	@echo "✅ Debug APK 已生成: build/app/outputs/flutter-apk/app-debug.apk"

## install: 安装APK到连接的设备
install:
	@echo "📲 安装应用到设备..."
	flutter install

# ========================================
# 测试命令
# ========================================

## test: 运行单元测试
test:
	@echo "🧪 运行测试..."
	flutter test

## test-intercom: 对讲功能编译和测试
test-intercom:
	@echo "🎤 对讲功能测试..."
	@bash scripts/build_and_test_intercom.sh

## analyze: 代码分析
analyze:
	@echo "🔍 代码分析..."
	flutter analyze

# ========================================
# 工具命令
# ========================================

## clean: 清理构建缓存
clean:
	@echo "🧹 清理构建缓存..."
	flutter clean
	@echo "✅ 清理完成"

## deps: 获取/更新依赖
deps:
	@echo "📦 获取依赖..."
	flutter pub get
	@echo "✅ 依赖获取完成"

## devices: 列出可用设备
devices:
	@echo "📱 可用设备列表:"
	@flutter devices

## convert-videos: 转换视频为H.264格式
convert-videos:
	@echo "🎬 视频格式转换工具"
	@echo "使用方法: make convert-videos DIR=/path/to/videos"
	@if [ -z "$(DIR)" ]; then \
		echo "❌ 错误: 请指定视频目录"; \
		echo "示例: make convert-videos DIR=./videos"; \
		exit 1; \
	fi
	@bash scripts/convert_videos_to_h264.sh $(DIR)

# ========================================
# 帮助命令
# ========================================

## help: 显示所有可用命令
help:
	@echo "=========================================="
	@echo "  智慧食安 Flutter 项目命令"
	@echo "=========================================="
	@echo ""
	@echo "📖 开发命令:"
	@echo "  make dev              - 启动开发模式（类似 pnpm run dev）+ 自动打开 DevTools"
	@echo "  make dev-profile      - 启动性能分析模式（Profile + DevTools）"
	@echo "  make restart          - 完全重启（clean + pub get + run）+ 自动打开 DevTools"
	@echo "  make hot-reload       - 热重载提示"
	@echo "  make hot-restart      - 热重启提示"
	@echo ""
	@echo "📋 日志命令:"
	@echo "  make logs             - 查看应用日志（过滤系统噪音）"
	@echo "  make logs-all         - 查看所有日志"
	@echo "  make logs-error       - 仅查看错误日志"
	@echo "  make logs-app         - 仅查看应用日志（AppLogger）"
	@echo ""
	@echo "🔨 构建命令:"
	@echo "  make build            - 生产包（Release，无FConsole）"
	@echo "  make quick-build      - 快速生产包（Release，无FConsole）"
	@echo "  make build-test       - 测试包（Profile，有FConsole）⭐"
	@echo "  make build-debug      - 调试包（Debug，有FConsole）"
	@echo "  make install          - 安装到连接的设备"
	@echo ""
	@echo "🧪 测试命令:"
	@echo "  make test             - 运行单元测试"
	@echo "  make test-intercom    - 对讲功能测试"
	@echo "  make analyze          - 代码分析"
	@echo ""
	@echo "🛠️  工具命令:"
	@echo "  make clean            - 清理构建缓存"
	@echo "  make deps             - 获取/更新依赖"
	@echo "  make devices          - 列出可用设备"
	@echo "  make convert-videos   - 转换视频格式（需指定DIR参数）"
	@echo ""
	@echo "💡 示例:"
	@echo "  make dev                              # 启动开发"
	@echo "  make logs                             # 查看日志"
	@echo "  make restart                          # 完全重启"
	@echo "  make convert-videos DIR=./videos      # 转换视频"
	@echo ""
	@echo "📚 更多信息: 查看 scripts/build/README.md"
	@echo ""
