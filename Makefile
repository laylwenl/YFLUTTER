.PHONY: dev staging prod build-dev build-staging build-prod build-ios clean gen help install restart format analyze test env-ohos env-original

# 默认目标
.DEFAULT_GOAL := help

# 颜色定义
BLUE := \033[0;34m
GREEN := \033[0;32m
YELLOW := \033[0;33m
RED := \033[0;31m
NC := \033[0m # No Color

## 开发命令

# 开发环境
dev:
	@echo "$(BLUE)🚀 启动开发环境...$(NC)"
	@dart scripts/merge_env.dart dev
	@dart run build_runner build --define=envied_generator:envied=path=.env.temp --delete-conflicting-outputs
	@echo "$(GREEN)✅ 环境配置生成完成$(NC)"
	@flutter run

# 测试环境
staging:
	@echo "$(BLUE)🚀 启动测试环境...$(NC)"
	@dart scripts/merge_env.dart staging
	@dart run build_runner build --define=envied_generator:envied=path=.env.temp --delete-conflicting-outputs
	@echo "$(GREEN)✅ 环境配置生成完成$(NC)"
	@flutter run

# 生产环境
prod:
	@echo "$(BLUE)🚀 启动生产环境...$(NC)"
	@dart scripts/merge_env.dart prod
	@dart run build_runner build --define=envied_generator:envied=path=.env.temp --delete-conflicting-outputs
	@echo "$(GREEN)✅ 环境配置生成完成$(NC)"
	@flutter run --release

## 打包命令

# 打包开发版本 (APK Debug)
build-dev:
	@echo "$(BLUE)📦 打包开发版本...$(NC)"
	@dart scripts/merge_env.dart dev
	@dart run build_runner build --define=envied_generator:envied=path=.env.temp --delete-conflicting-outputs
	@flutter build apk --debug
	@echo "$(GREEN)✅ 开发版本打包完成$(NC)"

# 打包测试版本 (APK Profile)
build-staging:
	@echo "$(BLUE)📦 打包测试版本...$(NC)"
	@dart scripts/merge_env.dart staging
	@dart run build_runner build --define=envied_generator:envied=path=.env.temp --delete-conflicting-outputs
	@flutter build apk --profile
	@echo "$(GREEN)✅ 测试版本打包完成$(NC)"

# 打包生产版本 (APK Release)
build-prod:
	@echo "$(BLUE)📦 打包生产版本...$(NC)"
	@dart scripts/merge_env.dart prod
	@dart run build_runner build --define=envied_generator:envied=path=.env.temp --delete-conflicting-outputs
	@flutter build apk --release
	@echo "$(GREEN)✅ 生产版本打包完成$(NC)"

# 打包 iOS (需要 macOS)
build-ios:
	@echo "$(BLUE)📦 打包 iOS 版本...$(NC)"
	@dart scripts/merge_env.dart prod
	@dart run build_runner build --define=envied_generator:envied=path=.env.temp --delete-conflicting-outputs
	@flutter build ios --release
	@echo "$(GREEN)✅ iOS 版本打包完成$(NC)"

## 工具命令

# 切换到鸿蒙环境
env-ohos:
	@echo "$(BLUE)🔄 切换到鸿蒙开发环境...$(NC)"
	@echo ""
	@echo "$(YELLOW)请在终端执行以下命令:$(NC)"
	@echo "  $(GREEN)source scripts/setup_ohos_env.sh$(NC)"
	@echo ""
	@echo "$(YELLOW)或者直接复制粘贴:$(NC)"
	@echo "  export JAVA_HOME=\"/usr/local/opt/openjdk@17/libexec/openjdk.jdk/Contents/Home\""
	@echo "  export PATH=\"\$$HOME/ohos-3.27.4/bin:\$$PATH\""
	@echo "  export PATH=\"/Applications/DevEco-Studio.app/Contents/tools/ohpm/bin:\$$PATH\""
	@echo "  export PATH=\"/Applications/DevEco-Studio.app/Contents/tools/hvigor/bin:\$$PATH\""
	@echo "  export FLUTTER_STORAGE_BASE_URL=https://storage.flutter-io.cn"
	@echo "  export FLUTTER_OHOS_STORAGE_BASE_URL=https://flutter-ohos.obs.cn-south-1.myhuaweicloud.com"
	@echo "  export PUB_HOSTED_URL=https://pub.flutter-io.cn"
	@echo ""

# 切换到原始环境
env-original:
	@echo "$(BLUE)🔄 切换到原始开发环境...$(NC)"
	@echo ""
	@echo "$(YELLOW)请在终端执行以下命令:$(NC)"
	@echo "  $(GREEN)source scripts/restore_original_env.sh$(NC)"
	@echo ""
	@echo "$(YELLOW)或者直接复制粘贴:$(NC)"
	@echo "  export JAVA_HOME=\"/Library/Java/JavaVirtualMachines/jdk-21.jdk/Contents/Home\""
	@echo "  export PATH=\"\$$HOME/flutter/bin:\$$PATH\""
	@echo "  unset FLUTTER_STORAGE_BASE_URL"
	@echo "  unset FLUTTER_OHOS_STORAGE_BASE_URL"
	@echo "  unset PUB_HOSTED_URL"
	@echo ""

# 安装依赖
install:
	@echo "$(BLUE)📦 安装依赖...$(NC)"
	@flutter pub get
	@echo "$(GREEN)✅ 依赖安装完成$(NC)"

# 生成代码（默认开发环境）
gen:
	@echo "$(BLUE)🔧 生成代码...$(NC)"
	@dart scripts/merge_env.dart dev
	@dart run build_runner build --define=envied_generator:envied=path=.env.temp --delete-conflicting-outputs
	@echo "$(GREEN)✅ 代码生成完成$(NC)"

# 清理构建缓存
clean:
	@echo "$(YELLOW)🧹 清理构建缓存...$(NC)"
	@flutter clean
	@dart run build_runner clean
	@rm -f .env.temp
	@echo "$(GREEN)✅ 清理完成$(NC)"

# 重启（清理后重新启动开发环境）
restart: clean dev

# 代码格式化
format:
	@echo "$(BLUE)✨ 格式化代码...$(NC)"
	@dart format lib/ test/
	@echo "$(GREEN)✅ 格式化完成$(NC)"

# 代码分析
analyze:
	@echo "$(BLUE)🔍 分析代码...$(NC)"
	@flutter analyze
	@echo "$(GREEN)✅ 分析完成$(NC)"

# 运行测试
test:
	@echo "$(BLUE)🧪 运行测试...$(NC)"
	@flutter test
	@echo "$(GREEN)✅ 测试完成$(NC)"

# 帮助信息
help:
	@echo "$(GREEN)智慧食安 - 可用命令:$(NC)"
	@echo ""
	@echo "$(YELLOW)开发命令:$(NC)"
	@echo "  $(BLUE)make dev$(NC)              - 启动开发环境"
	@echo "  $(BLUE)make staging$(NC)          - 启动测试环境"
	@echo "  $(BLUE)make prod$(NC)             - 启动生产环境"
	@echo "  $(BLUE)make restart$(NC)          - 清理并重启开发环境"
	@echo ""
	@echo "$(YELLOW)打包命令:$(NC)"
	@echo "  $(BLUE)make build-dev$(NC)        - 打包开发版本 (Debug)"
	@echo "  $(BLUE)make build-staging$(NC)    - 打包测试版本 (Profile)"
	@echo "  $(BLUE)make build-prod$(NC)       - 打包生产版本 (Release)"
	@echo "  $(BLUE)make build-ios$(NC)        - 打包 iOS 版本"
	@echo ""
	@echo "$(YELLOW)工具命令:$(NC)"
	@echo "  $(BLUE)make install$(NC)          - 安装依赖"
	@echo "  $(BLUE)make gen$(NC)              - 生成代码"
	@echo "  $(BLUE)make clean$(NC)            - 清理构建缓存"
	@echo "  $(BLUE)make format$(NC)           - 格式化代码"
	@echo "  $(BLUE)make analyze$(NC)          - 分析代码"
	@echo "  $(BLUE)make test$(NC)             - 运行测试"
	@echo "  $(BLUE)make help$(NC)             - 显示此帮助信息"
	@echo ""
	@echo "$(YELLOW)环境切换:$(NC)"
	@echo "  $(BLUE)make env-ohos$(NC)         - 切换到鸿蒙环境 (Java 17 + Flutter 3.27.5-ohos)"
	@echo "  $(BLUE)make env-original$(NC)     - 切换到原始环境 (Java 21 + Flutter 3.43)"
	@echo ""
	@echo "$(RED)⚠️  注意: 环境切换后需要在同一终端继续操作$(NC)"
	@echo ""
