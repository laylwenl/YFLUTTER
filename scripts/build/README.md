# 📦 智慧食安 APK 打包工具

这个目录包含了智慧食安应用的自动化打包脚本，帮助你快速生成 Android APK 文件。

---

## 🚀 快速开始

### macOS / Linux 用户

```bash
# 1. 进入脚本目录
cd scripts/build

# 2. 添加执行权限（首次使用）
chmod +x *.sh

# 3. 运行打包脚本
./build_apk.sh
```

### Windows 用户

```bash
# 1. 进入脚本目录
cd scripts\build

# 2. 双击运行或命令行执行
build_apk.bat
```

---

## 📁 文件说明

| 文件 | 平台 | 说明 |
|------|------|------|
| `build_apk.sh` | macOS/Linux | 完整打包脚本（清理+依赖+打包） |
| `build_apk.bat` | Windows | 完整打包脚本（清理+依赖+打包） |
| `quick_build.sh` | macOS/Linux | 快速打包脚本（仅打包，速度快） |
| `README.md` | 通用 | 本文件，完整打包指南 |

---

## 🎯 使用场景

### 场景1：首次打包 / 发布正式版本
使用 `build_apk.sh` 或 `build_apk.bat`

**特点：**
- ✅ 清理旧的构建缓存
- ✅ 更新项目依赖
- ✅ 生成所有架构的 APK
- ✅ 自动重命名为"智慧食安-v版本号-架构.apk"
- ⏱️ 耗时：3-5分钟

**命令：**
```bash
# macOS/Linux
./build_apk.sh

# Windows
build_apk.bat
```

---

### 场景2：日常开发测试
使用 `quick_build.sh`

**特点：**
- ✅ 不清理缓存，速度快
- ✅ 只生成 ARM64 版本（适用于大多数手机）
- ✅ 自动重命名
- ⏱️ 耗时：1-2分钟

**命令：**
```bash
# macOS/Linux
./quick_build.sh
```

---

## 📱 生成的 APK 文件

打包完成后，APK 文件会保存在项目根目录的 `release_apk/` 文件夹中：

```
项目根目录/
├── release_apk/
│   ├── 智慧食安-v1.0.0-arm64.apk    ⭐ 推荐（大多数手机）
│   ├── 智慧食安-v1.0.0-armv7.apk    （老旧手机）
│   └── 智慧食安-v1.0.0-x86_64.apk   （模拟器）
└── scripts/
    └── build/
        └── ...
```

### APK 架构选择指南

| 架构 | 适用设备 | 文件大小 | 推荐度 |
|------|----------|----------|--------|
| **ARM64** | 2016年后的大多数手机 | ~50MB | ⭐⭐⭐⭐⭐ |
| ARMv7 | 2016年前的老旧手机 | ~45MB | ⭐⭐⭐ |
| x86_64 | Android 模拟器 | ~55MB | ⭐⭐ |

**💡 建议：** 如果不确定，使用 **ARM64** 版本即可。

---

## 🔧 手动打包命令

如果不想使用脚本，也可以手动执行命令：

```bash
# 1. 清理（可选）
flutter clean

# 2. 获取依赖（可选）
flutter pub get

# 3. 打包 APK
flutter build apk --release --split-per-abi

# 4. 查看生成的 APK
ls -lh build/app/outputs/flutter-apk/
```

生成的 APK 位置：
- `build/app/outputs/flutter-apk/app-arm64-v8a-release.apk`
- `build/app/outputs/flutter-apk/app-armeabi-v7a-release.apk`
- `build/app/outputs/flutter-apk/app-x86_64-release.apk`

---

## ⚙️ 修改配置

### 修改应用名称

编辑 `android/app/src/main/AndroidManifest.xml`：

```xml
<application
    android:label="智慧食安"  <!-- 修改这里 -->
    ...>
```

### 修改版本号

编辑项目根目录的 `pubspec.yaml`：

```yaml
version: 1.0.0+1
#        ↑     ↑
#     版本号  构建号
```

- **版本号**（1.0.0）：显示给用户看的版本
- **构建号**（+1）：内部版本号，每次发布时递增

---

## 📲 安装 APK

### 方法1：USB 连接安装

```bash
# 1. 连接手机到电脑
# 2. 开启手机的 USB 调试模式
# 3. 执行安装命令
adb install release_apk/智慧食安-v1.0.0-arm64.apk
```

### 方法2：文件传输安装

1. 将 APK 文件传输到手机（微信、QQ、数据线等）
2. 在手机上打开文件管理器
3. 找到 APK 文件并点击安装
4. 允许"安装未知来源应用"权限

### 方法3：扫码下载安装

1. 将 APK 上传到服务器
2. 生成下载链接和二维码
3. 手机扫码下载安装

---

## ⚠️ 常见问题

### 1. 提示"权限不足"（macOS/Linux）

```bash
chmod +x build_apk.sh quick_build.sh
```

### 2. 提示"flutter 命令未找到"

确保 Flutter 已正确安装并添加到环境变量：

```bash
flutter --version
```

如果未安装，请访问：https://flutter.dev/docs/get-started/install

### 3. 打包失败

尝试手动清理后重新打包：

```bash
cd ../..  # 回到项目根目录
flutter clean
flutter pub get
cd scripts/build
./build_apk.sh
```

### 4. 中文文件名乱码（Windows）

- 确保命令行使用 UTF-8 编码
- 或者手动重命名 APK 文件

### 5. 手机无法安装 APK

- 检查手机是否允许"安装未知来源应用"
- 确保下载的 APK 文件完整（检查文件大小）
- 尝试卸载旧版本后重新安装

---

## � 发布流程建议

1. **开发阶段**：使用 `quick_build.sh` 快速打包测试
2. **测试阶段**：使用 `build_apk.sh` 生成完整版本
3. **发布阶段**：
   - 更新 `pubspec.yaml` 中的版本号
   - 运行 `build_apk.sh` 生成正式版本
   - 测试所有架构的 APK
   - 上传到应用商店或分发平台

---

## 🎉 打包成功示例

```
==========================================
  智慧食安 APK 自动打包工具
==========================================

🧹 清理旧的构建文件...
✅ 清理完成

📦 获取项目依赖...
✅ 依赖获取完成

🔨 开始打包 APK (Release 版本，分架构)...
   这可能需要几分钟时间，请耐心等待...
✅ 打包成功！

� 重命名 APK 文件...
  ✓ 智慧食安-v1.0.0-arm64.apk
  ✓ 智慧食安-v1.0.0-armv7.apk
  ✓ 智慧食安-v1.0.0-x86_64.apk

==========================================
  打包完成！
==========================================

📂 APK 文件位置: release_apk/

📱 APK 文件列表:
   48M  release_apk/智慧食安-v1.0.0-arm64.apk
   43M  release_apk/智慧食安-v1.0.0-armv7.apk
   52M  release_apk/智慧食安-v1.0.0-x86_64.apk

💡 推荐安装: 智慧食安-v1.0.0-arm64.apk (适用于大多数手机)
```

---

## 📞 技术支持

如有问题，请联系开发团队。

**祝你打包顺利！** 🎊
