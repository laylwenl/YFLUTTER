# 实时执法模块

## 功能概述

实时执法模块是监管侧的核心功能，提供执法记录的实时采集能力。

## 功能特性

### 已实现
- ✅ 相机预览（全屏显示）
- ✅ 拍照功能
- ✅ 录像功能
- ✅ 录音功能（UI已完成，待实现）
- ✅ 前后摄像头切换
- ✅ GPS定位和显示
- ✅ 水印信息显示（设备ID、时间、GPS位置）
- ✅ 控制面板（拍照、录像、录音、切换摄像头）
- ✅ 权限管理

### 待实现
- ⏳ WebSocket通信
- ⏳ 视频推流（RTMP）
- ⏳ 双向对讲
- ⏳ 文件存储和管理
- ⏳ 执法会话管理
- ⏳ 文件上传

## 目录结构

```
realtime_enforcement/
├── bindings/
│   └── realtime_enforcement_binding.dart    # 依赖注入
├── controllers/
│   └── realtime_enforcement_controller.dart # 控制器
├── views/
│   └── realtime_enforcement_view.dart       # 主视图
├── widgets/
│   ├── control_panel_widget.dart            # 控制面板
│   └── watermark_widget.dart                # 水印信息
└── README.md
```

## 使用方法

### 1. 从监管侧首页进入

在监管侧首页，点击"执法仪"模块下的"实时执法"按钮。

### 2. 权限授予

首次使用时，需要授予以下权限：
- 相机权限
- 麦克风权限
- 定位权限

### 3. 功能操作

#### 拍照
点击底部控制面板的"拍照"按钮，即可拍摄照片。

#### 录像
1. 点击"录像"按钮开始录制
2. 录制过程中按钮变为红色"停止"
3. 再次点击停止录制

#### 录音
1. 点击"录音"按钮开始录音
2. 录音过程中按钮变为红色"停止"
3. 再次点击停止录音

#### 切换摄像头
点击"切换"按钮可在前后摄像头之间切换。

## 界面布局

```
┌─────────────────────────────────┐
│  [返回]          [网络状态]      │  ← 顶部状态栏
│                                 │
│  设备ID: 未连接                  │
│  时间: 2024-02-27 10:40:23      │  ← 水印信息
│  GPS: 38.123456, 106.123456     │
│  [推流中]                        │
│                                 │
│                                 │
│                                 │
│        相机预览区域              │  ← 全屏相机预览
│                                 │
│                                 │
│                                 │
│                                 │
│  [拍照] [录像] [录音] [切换]     │  ← 控制面板
└─────────────────────────────────┘
```

## 技术实现

### 相机
使用 `camera` 插件实现相机预览、拍照和录像功能。

### 定位
使用 `geolocator` 插件实现GPS定位和位置监听。

### 权限
使用 `permission_handler` 插件管理应用权限。

### 状态管理
使用 GetX 进行状态管理和依赖注入。

## 配置要求

### Android
在 `android/app/src/main/AndroidManifest.xml` 中添加权限：
```xml
<uses-permission android:name="android.permission.CAMERA" />
<uses-permission android:name="android.permission.RECORD_AUDIO" />
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
```

### iOS
在 `ios/Runner/Info.plist` 中添加权限描述：
```xml
<key>NSCameraUsageDescription</key>
<string>需要使用相机进行执法记录</string>
<key>NSMicrophoneUsageDescription</key>
<string>需要使用麦克风进行录音</string>
<key>NSLocationWhenInUseUsageDescription</key>
<string>需要获取位置信息</string>
```

## 下一步开发

1. 实现WebSocket通信服务
2. 集成RTMP推流功能
3. 实现文件存储服务
4. 实现执法会话管理
5. 实现文件上传功能
6. 添加双向对讲功能

## 注意事项

1. 必须在真机上测试，模拟器可能无法正常使用相机和定位功能
2. 确保已授予所有必要的权限
3. 录像和拍照会暂时占用相机资源，期间无法进行推流
4. GPS定位需要在户外或信号良好的地方才能获取准确位置
