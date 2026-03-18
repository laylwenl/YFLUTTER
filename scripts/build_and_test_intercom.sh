#!/bin/bash

# 对讲功能修复 - 编译和测试脚本

echo "=========================================="
echo "对讲功能修复 - 编译和测试"
echo "=========================================="
echo ""

# 进入项目目录
cd "$(dirname "$0")/.." || exit 1

echo "📦 步骤 1: 清理构建缓存..."
flutter clean
echo "✅ 清理完成"
echo ""

echo "📥 步骤 2: 获取依赖..."
flutter pub get
echo "✅ 依赖获取完成"
echo ""

echo "🔍 步骤 3: 代码分析..."
flutter analyze lib/app/services/audio_mode_service.dart
flutter analyze lib/app/modules/supervision/realtime_enforcement/controllers/realtime_enforcement_controller.dart
echo "✅ 代码分析完成"
echo ""

echo "🔨 步骤 4: 编译 APK (Release)..."
flutter build apk --release
echo "✅ APK 编译完成"
echo ""

echo "📱 步骤 5: 安装到设备..."
flutter install
echo "✅ 安装完成"
echo ""

echo "=========================================="
echo "✅ 编译和安装完成！"
echo "=========================================="
echo ""
echo "📋 测试步骤："
echo "1. 打开应用，进入实时执法页面"
echo "2. 点击开始推流"
echo "3. 在电脑端（调度中心）发起对讲"
echo "4. 测试双向通话："
echo "   - 手机说话 → 电脑能听到"
echo "   - 电脑说话 → 手机能听到（无回声）"
echo ""
echo "📊 查看日志："
echo "adb logcat | grep -E 'AudioMode|对讲'"
echo ""
echo "📖 详细测试指南："
echo "查看 INTERCOM_TEST_GUIDE.md"
echo ""
