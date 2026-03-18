@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion

REM 智慧食安 APK 自动打包脚本 (Windows 版本)
REM 使用方法: 双击运行或在命令行执行 build_apk.bat

REM 切换到项目根目录
cd /d "%~dp0..\.."

echo ==========================================
echo   智慧食安 APK 自动打包工具
echo ==========================================
echo.

REM 清理旧的构建文件
echo 🧹 清理旧的构建文件...
call flutter clean
echo ✅ 清理完成
echo.

REM 获取依赖
echo 📦 获取项目依赖...
call flutter pub get
echo ✅ 依赖获取完成
echo.

REM 开始打包
echo 🔨 开始打包 APK (Release 版本，分架构)...
echo    这可能需要几分钟时间，请耐心等待...
call flutter build apk --release --split-per-abi

REM 检查打包是否成功
if %errorlevel% equ 0 (
    echo.
    echo ✅ 打包成功！
    echo.
    
    REM 创建输出目录
    set OUTPUT_DIR=release_apk
    if not exist !OUTPUT_DIR! mkdir !OUTPUT_DIR!
    
    REM 获取版本号（从 pubspec.yaml）
    for /f "tokens=2" %%a in ('findstr /r "^version:" pubspec.yaml') do (
        for /f "tokens=1 delims=+" %%b in ("%%a") do set VERSION=%%b
    )
    
    REM 重命名并复制 APK 文件
    echo 📝 重命名 APK 文件...
    
    REM ARM64 版本（推荐，适用于大多数现代手机）
    if exist "build\app\outputs\flutter-apk\app-arm64-v8a-release.apk" (
        copy /Y "build\app\outputs\flutter-apk\app-arm64-v8a-release.apk" "!OUTPUT_DIR!\智慧食安-v!VERSION!-arm64.apk" >nul
        echo   ✓ 智慧食安-v!VERSION!-arm64.apk
    )
    
    REM ARMv7 版本（适用于老旧手机）
    if exist "build\app\outputs\flutter-apk\app-armeabi-v7a-release.apk" (
        copy /Y "build\app\outputs\flutter-apk\app-armeabi-v7a-release.apk" "!OUTPUT_DIR!\智慧食安-v!VERSION!-armv7.apk" >nul
        echo   ✓ 智慧食安-v!VERSION!-armv7.apk
    )
    
    REM x86_64 版本（适用于模拟器）
    if exist "build\app\outputs\flutter-apk\app-x86_64-release.apk" (
        copy /Y "build\app\outputs\flutter-apk\app-x86_64-release.apk" "!OUTPUT_DIR!\智慧食安-v!VERSION!-x86_64.apk" >nul
        echo   ✓ 智慧食安-v!VERSION!-x86_64.apk
    )
    
    echo.
    echo ==========================================
    echo   打包完成！
    echo ==========================================
    echo.
    echo 📂 APK 文件位置: !OUTPUT_DIR!\
    echo.
    echo 📱 APK 文件列表:
    dir /b "!OUTPUT_DIR!\*.apk"
    echo.
    echo 💡 推荐安装: 智慧食安-v!VERSION!-arm64.apk (适用于大多数手机)
    echo.
    
) else (
    echo.
    echo ❌ 打包失败！请检查错误信息。
    echo.
    exit /b 1
)

pause
