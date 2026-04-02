.PHONY: all run clean build test analyze format generate

# App Variables
APP_NAME=flutter_base_architecture
FLUTTER=flutter
DART=dart

# Commands
help:
	@echo "可用命令："
	@echo "  make get         - 获取依赖 (flutter pub get)"
	@echo "  make dev         - 运行开发环境 (lib/main_dev.dart)"
	@echo "  make run         - 运行正式环境 (lib/main.dart)"
	@echo "  make clean       - 清理项目 (flutter clean)"
	@echo "  make generate    - 运行 build_runner 生成代码"
	@echo "  make analyze     - 检查代码质量"
	@echo "  make format      - 格式化代码"
	@echo "  make test        - 运行完整测试包"

get:
	$(FLUTTER) pub get

dev:
	$(FLUTTER) run -t lib/main_dev.dart

run:
	$(FLUTTER) run -t lib/main.dart

clean:
	$(FLUTTER) clean
	$(FLUTTER) pub get

generate:
	$(DART) run build_runner build --delete-conflicting-outputs

analyze:
	$(FLUTTER) analyze

format:
	$(DART) format .

test:
	./scripts/test.sh

build-docs-web:
	@echo "正在编译 Flutter Web 文档预览版..."
	$(FLUTTER) build web --release --base-href "/docs/flutter_web/"
	@rm -rf docs/flutter_web
	@mkdir -p docs/flutter_web
	@cp -r build/web/* docs/flutter_web/
	@echo "✅ 编译完成，产物已复制到 docs/flutter_web"
