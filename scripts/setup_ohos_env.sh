#!/bin/bash
###
 # @Author: 刘文龙
 # @Description: 切换到鸿蒙开发环境（Java 17 + Flutter 3.27.5-ohos）
 # @Date: 2026-03-31 17:10:00
### 

echo "=========================================="
echo "切换到鸿蒙开发环境"
echo "=========================================="
echo ""

echo "1️⃣ 切换到 Java 17..."
echo "----------------------------------------"

# 使用 Homebrew 安装的 Java 17
if [ -d "/usr/local/opt/openjdk@17" ]; then
    export JAVA_HOME="/usr/local/opt/openjdk@17/libexec/openjdk.jdk/Contents/Home"
    echo "✅ Java 17 路径: $JAVA_HOME"
else
    echo "❌ 未找到 Java 17，请先安装："
    echo "   brew install openjdk@17"
    exit 1
fi

export PATH="$JAVA_HOME/bin:$PATH"
echo "Java 版本: $(java -version 2>&1 | head -1)"
echo ""

echo "2️⃣ 切换到 Flutter 3.27.5-ohos-1.0.4..."
echo "----------------------------------------"

# 使用 OpenHarmony 版 Flutter 3.27.5
FLUTTER_OHOS_PATH="$HOME/ohos-3.27.4"

if [ ! -d "$FLUTTER_OHOS_PATH" ]; then
    echo "❌ 未找到鸿蒙版 Flutter: $FLUTTER_OHOS_PATH"
    echo "请先下载并安装鸿蒙版 Flutter"
    exit 1
fi

export PATH="$FLUTTER_OHOS_PATH/bin:$PATH"
export FLUTTER_ROOT="$FLUTTER_OHOS_PATH"

# 设置鸿蒙相关环境变量
export FLUTTER_STORAGE_BASE_URL=https://storage.flutter-io.cn
export FLUTTER_OHOS_STORAGE_BASE_URL=https://flutter-ohos.obs.cn-south-1.myhuaweicloud.com
export PUB_HOSTED_URL=https://pub.flutter-io.cn

# 设置 HarmonyOS SDK 路径
export HOS_SDK_HOME="/Applications/DevEco-Studio.app/Contents/sdk/default/openharmony"
export DEVECO_SDK_HOME="/Applications/DevEco-Studio.app/Contents/sdk"

# 添加 ohpm 和 hvigorw 到 PATH
export PATH="/Applications/DevEco-Studio.app/Contents/tools/ohpm/bin:$PATH"
export PATH="/Applications/DevEco-Studio.app/Contents/tools/hvigor/bin:$PATH"

echo "✅ Flutter 路径: $FLUTTER_OHOS_PATH"
echo "Flutter 版本: $(flutter --version 2>&1 | head -1)"
echo ""

echo "3️⃣ 验证环境..."
echo "----------------------------------------"
echo "Java: $(java -version 2>&1 | head -1)"
echo "Flutter: $(flutter --version 2>&1 | head -1)"
echo "Dart: $(dart --version 2>&1)"
echo ""
echo "HarmonyOS SDK: $HOS_SDK_HOME"
echo ""

echo "=========================================="
echo "✅ 鸿蒙环境切换完成"
echo "=========================================="
echo ""
echo "💡 提示："
echo "1. 当前 shell 会话已切换到鸿蒙环境"
echo "2. 如需在新终端使用，请重新执行此脚本"
echo "3. 现在可以进行鸿蒙开发了"
echo ""
echo "📝 常用命令："
echo "   flutter pub get              # 获取依赖"
echo "   flutter build har --debug    # 编译 HAR 包"
echo "   flutter clean                # 清理构建缓存"
