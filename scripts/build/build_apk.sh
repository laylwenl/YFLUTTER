#!/bin/bash

# 智慧食安 APK 自动打包脚本
# 使用方法: chmod +x build_apk.sh && ./build_apk.sh

# 切换到项目根目录
cd "$(dirname "$0")/../.." || exit 1

echo "=========================================="
echo "  智慧食安 APK 自动打包工具"
echo "=========================================="
echo ""

# 清理旧的构建文件
echo "🧹 清理旧的构建文件..."
flutter clean
echo "✅ 清理完成"
echo ""

# 获取依赖
echo "📦 获取项目依赖..."
flutter pub get
echo "✅ 依赖获取完成"
echo ""

# 开始打包
echo "🔨 开始打包 APK (Release 版本，分架构)..."
echo "   这可能需要几分钟时间，请耐心等待..."
flutter build apk --release --split-per-abi

# 检查打包是否成功
if [ $? -eq 0 ]; then
    echo ""
    echo "✅ 打包成功！"
    echo ""
    
    # 创建输出目录
    OUTPUT_DIR="release_apk"
    mkdir -p $OUTPUT_DIR
    
    # 获取版本号（从 pubspec.yaml）
    VERSION=$(grep "^version:" pubspec.yaml | awk '{print $2}' | cut -d'+' -f1)
    
    # 重命名并复制 APK 文件
    echo "📝 重命名 APK 文件..."
    
    # ARM64 版本（推荐，适用于大多数现代手机）
    if [ -f "build/app/outputs/flutter-apk/app-arm64-v8a-release.apk" ]; then
        cp build/app/outputs/flutter-apk/app-arm64-v8a-release.apk "$OUTPUT_DIR/智慧食安-v${VERSION}-arm64.apk"
        echo "  ✓ 智慧食安-v${VERSION}-arm64.apk"
    fi
    
    # ARMv7 版本（适用于老旧手机）
    if [ -f "build/app/outputs/flutter-apk/app-armeabi-v7a-release.apk" ]; then
        cp build/app/outputs/flutter-apk/app-armeabi-v7a-release.apk "$OUTPUT_DIR/智慧食安-v${VERSION}-armv7.apk"
        echo "  ✓ 智慧食安-v${VERSION}-armv7.apk"
    fi
    
    # x86_64 版本（适用于模拟器）
    if [ -f "build/app/outputs/flutter-apk/app-x86_64-release.apk" ]; then
        cp build/app/outputs/flutter-apk/app-x86_64-release.apk "$OUTPUT_DIR/智慧食安-v${VERSION}-x86_64.apk"
        echo "  ✓ 智慧食安-v${VERSION}-x86_64.apk"
    fi
    
    echo ""
    echo "=========================================="
    echo "  打包完成！"
    echo "=========================================="
    echo ""
    echo "📂 APK 文件位置: $OUTPUT_DIR/"
    echo ""
    echo "📱 APK 文件列表:"
    ls -lh $OUTPUT_DIR/*.apk | awk '{printf "   %s  %s\n", $5, $9}'
    echo ""
    echo "💡 推荐安装: 智慧食安-v${VERSION}-arm64.apk (适用于大多数手机)"
    echo ""
    
else
    echo ""
    echo "❌ 打包失败！请检查错误信息。"
    echo ""
    exit 1
fi
