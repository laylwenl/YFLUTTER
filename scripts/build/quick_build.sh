#!/bin/bash

# 智慧食安 APK 快速打包脚本（不清理缓存）
# 使用方法: chmod +x quick_build.sh && ./quick_build.sh

# 切换到项目根目录
cd "$(dirname "$0")/../.." || exit 1

echo "=========================================="
echo "  智慧食安 APK 快速打包"
echo "=========================================="
echo ""

# 开始打包
echo "🔨 开始打包 APK..."
flutter build apk --release --split-per-abi

# 检查打包是否成功
if [ $? -eq 0 ]; then
    echo ""
    echo "✅ 打包成功！"
    echo ""
    
    # 创建输出目录
    OUTPUT_DIR="release_apk"
    mkdir -p $OUTPUT_DIR
    
    # 获取版本号
    VERSION=$(grep "^version:" pubspec.yaml | awk '{print $2}' | cut -d'+' -f1)
    
    # 复制主要的 ARM64 版本（大多数手机使用）
    if [ -f "build/app/outputs/flutter-apk/app-arm64-v8a-release.apk" ]; then
        cp build/app/outputs/flutter-apk/app-arm64-v8a-release.apk "$OUTPUT_DIR/智慧食安-v${VERSION}-arm64.apk"
        echo "📱 APK 已生成: $OUTPUT_DIR/智慧食安-v${VERSION}-arm64.apk"
        
        # 显示文件大小
        SIZE=$(ls -lh "$OUTPUT_DIR/智慧食安-v${VERSION}-arm64.apk" | awk '{print $5}')
        echo "📦 文件大小: $SIZE"
    fi
    
    echo ""
    echo "✅ 完成！"
    echo ""
    
else
    echo ""
    echo "❌ 打包失败！"
    echo ""
    exit 1
fi
