# RTMP 推流方案迁移总结

## 📅 迁移时间
2025年3月23日

## 🎯 迁移目标
解决实时执法页面相机预览黑屏问题，实现：
- ✅ 默认显示相机预览（不需要推流）
- ✅ 拍照功能
- ✅ 录像功能  
- ✅ RTMP 推流功能
- ✅ 避免 Virtual Display 导致的黑屏问题

## 📦 技术方案

### 旧方案（已废弃）
- `apivideo_live_stream: ^1.2.0` - 只支持推流，预览需要推流才显示
- `camera: ^0.10.5+9` - 单独用于录像和拍照
- **问题**：双控制器架构复杂，`apivideo_live_stream` 默认无预览

### 新方案（当前）
- `rtmp_streaming: ^1.0.3` - 统一的相机+推流+录像解决方案
- `camera: ^0.11.0+2` - 作为 `rtmp_streaming` 的依赖

## 🔧 核心改动

### 1. 依赖更新 (`pubspec.yaml`)
```yaml
dependencies:
  rtmp_streaming: ^1.0.3          # RTMP推流+录像+拍照一体化
  camera: ^0.11.0+2               # rtmp_streaming依赖
```

### 2. 服务层重写 (`rtmp_streaming_service.dart`)

**API 特点**：
- `CameraController` 构造函数：`CameraController(ResolutionPreset, enableAudio, androidUseOpenGL)`
- `initialize(CameraDescription)` - 需要传入相机描述
- `startVideoStreaming(url)` - 开始推流
- `stopVideoStreaming()` - 停止推流
- `startVideoRecording(path)` - 开始录像
- `stopVideoRecording()` - 停止录像（返回 void）
- `startVideoRecordingAndStreaming(path, url)` - 同时录像和推流
- `stopRecordingOrStreaming()` - 停止所有操作
- `takePicture(path)` - 拍照（需要传入路径）
- `switchCamera(name)` - 切换摄像头（使用相机名称）

**关键代码**：
```dart
// 创建控制器
_controller = CameraController(
  ResolutionPreset.high,
  enableAudio: true,
  androidUseOpenGL: false, // 避免黑屏
);

// 初始化（需要传入 CameraDescription）
await _controller!.initialize(_currentCamera!);

// 开始推流
await _controller!.startVideoStreaming(rtmpUrl);

// 拍照（需要路径）
await _controller!.takePicture(savePath);
```

### 3. Controller 更新

**类型声明**：
```dart
// 使用 dynamic 避免类型冲突
dynamic get cameraController => rtmpStreamingService.controller;
```

**推流调用**：
```dart
final success = await rtmpStreamingService.startStreaming(
  rtmpUrl: selectedUrl,
  bitrate: 1200 * 1024, // 1200 kbps
  androidUseOpenGL: false,
);
```

### 4. View 更新

**导入**：
```dart
import 'package:camera/camera.dart'; // 使用标准 camera 包
```

**预览组件**：
```dart
// 使用标准 CameraPreview（rtmp_streaming 兼容）
if (cameraController != null && cameraController.value.isInitialized) {
  return CameraPreview(cameraController);
}
```

### 5. Android Manifest 修复

```xml
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE" 
                 android:maxSdkVersion="29"
                 tools:replace="android:maxSdkVersion" />
```

## ✅ 功能验证清单

- [ ] 默认进入页面显示相机预览（不推流）
- [ ] 拍照功能正常
- [ ] 录像功能正常
- [ ] RTMP 推流功能正常
- [ ] 切换摄像头功能正常
- [ ] 调度中心调度推流正常
- [ ] 对讲功能正常
- [ ] 应用后台恢复正常

## 🐛 已知问题与解决方案

### 1. CameraController 类型冲突 ✅ 已解决

**问题**：
```
'CameraController' is not a subtype of type 'CameraController' where
  CameraController is from package:rtmp_streaming/camera.dart
  CameraController is from package:camera/src/camera_controller.dart
```

**原因**：`camera` 包和 `rtmp_streaming` 包都有 `CameraController` 类型

**解决方案**：
- ✅ Controller 层：`import 'package:rtmp_streaming/camera.dart';`
- ✅ View 层：`import 'package:rtmp_streaming/camera.dart';`
- ✅ Service 层：`import 'package:rtmp_streaming/camera.dart';`
- ⚠️ **关键**：整个 realtime_enforcement 模块统一使用 `rtmp_streaming/camera.dart`

### 2. Null 安全问题 ✅ 已解决

**问题**：
```dart
if (cameraController != null && cameraController.value.isInitialized) {
  // Error: A value of type 'bool?' can't be assigned to a variable of type 'bool'
}
```

**解决方案**：
```dart
if (cameraController != null && (cameraController.value.isInitialized ?? false)) {
  return CameraPreview(cameraController);
}
```

### 3. 其他已知限制

1. **录像路径管理**：`rtmp_streaming` 的 `stopVideoRecording()` 返回 void，需要在调用 `startVideoRecording(path)` 时自己保存路径
2. **推流统计**：`rtmp_streaming` 不提供 videoBitrate 和 audioBitrate 实时统计

## 📝 注意事项

1. **导入统一性 ⚠️ 非常重要**：
   - Service 层：`import 'package:rtmp_streaming/camera.dart';`
   - Controller 层：`import 'package:rtmp_streaming/camera.dart';`
   - View 层：`import 'package:rtmp_streaming/camera.dart';`
   - **整个 realtime_enforcement 模块必须统一使用 `rtmp_streaming/camera.dart`**
   - ❌ 不要混用 `package:camera/camera.dart`，会导致类型冲突

2. **Null 安全**：
   - `cameraController.value.isInitialized` 返回 `bool?`
   - 使用时需要：`(cameraController.value.isInitialized ?? false)`

3. **API 差异**：
   - `rtmp_streaming` 的 API 与标准 `camera` 插件不同
   - 构造函数参数顺序不同
   - 某些方法返回值不同

4. **设备兼容性**：
   - `androidUseOpenGL: false` 避免黑屏问题
   - 支持 Android 和 iOS

## 🔗 参考资料

- [rtmp_streaming 官方文档](https://pub.dev/packages/rtmp_streaming)
- [rtmp_streaming 示例代码](https://pub.dev/packages/rtmp_streaming/example)
- [camera 官方文档](https://pub.dev/packages/camera)

## 👨‍💻 下一步

1. 在 TDT-MA01 设备上测试所有功能
2. 验证黑屏问题是否解决
3. 测试推流稳定性
4. 测试录像和拍照质量
5. 如有问题，考虑进一步优化或回退方案
