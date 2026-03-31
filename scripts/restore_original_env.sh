#!/bin/bash
###
 # @Author: 刘文龙
 # @Description: 恢复原始开发环境（Java 21 + Flutter 3.24）
 # @Date: 2026-03-31 17:00:00
### 

echo "=========================================="
echo "恢复原始开发环境"
echo "=========================================="
echo ""

echo "1️⃣ 切换到 Java 21..."
echo "----------------------------------------"

# 使用系统安装的 Java 21
if [ -d "/Library/Java/JavaVirtualMachines/jdk-21.jdk" ]; then
    export JAVA_HOME="/Library/Java/JavaVirtualMachines/jdk-21.jdk/Contents/Home"
    echo "✅ Java 21 路径: $JAVA_HOME"
elif [ -d "/usr/local/opt/openjdk@21" ]; then
    export JAVA_HOME="/usr/local/opt/openjdk@21/libexec/openjdk.jdk/Contents/Home"
    echo "✅ Java 21 路径: $JAVA_HOME"
else
    echo "❌ 未找到 Java 21，请先安装："
    echo "   brew install openjdk@21"
    exit 1
fi

export PATH="$JAVA_HOME/bin:$PATH"
echo "Java 版本: $(java -version 2>&1 | head -1)"
echo ""

echo "2️⃣ 切换到 Flutter 3.43（原始版本）..."
echo "----------------------------------------"

# 使用 ~/flutter (3.43.0)
ORIGINAL_FLUTTER_PATH="$HOME/flutter"

if [ ! -d "$ORIGINAL_FLUTTER_PATH" ]; then
    echo "❌ 未找到原始 Flutter 安装: $ORIGINAL_FLUTTER_PATH"
    exit 1
fi

export PATH="$ORIGINAL_FLUTTER_PATH/bin:$PATH"
export FLUTTER_ROOT="$ORIGINAL_FLUTTER_PATH"

# 清除鸿蒙相关的环境变量
unset FLUTTER_STORAGE_BASE_URL
unset FLUTTER_OHOS_STORAGE_BASE_URL
unset PUB_HOSTED_URL
unset HOS_SDK_HOME
unset DEVECO_SDK_HOME

echo "✅ Flutter 路径: $ORIGINAL_FLUTTER_PATH"
echo "Flutter 版本: $(flutter --version | head -1)"
echo ""

echo "3️⃣ 验证环境..."
echo "----------------------------------------"
echo "Java: $(java -version 2>&1 | head -1)"
echo "Flutter: $(flutter --version | head -1)"
echo "Dart: $(dart --version 2>&1)"
echo ""

echo "=========================================="
echo "✅ 环境恢复完成"
echo "=========================================="
echo ""
echo "💡 提示："
echo "1. 当前 shell 会话已切换到原始环境"
echo "2. 如需在新终端使用，请重新执行此脚本"
echo "3. 或者将以下内容添加到 ~/.zshrc 或 ~/.bash_profile："
echo ""
echo "   export JAVA_HOME=\"$JAVA_HOME\""
echo "   export PATH=\"$ORIGINAL_FLUTTER_PATH/bin:\$PATH\""
echo ""
echo "4. 现在可以运行: make restart"
