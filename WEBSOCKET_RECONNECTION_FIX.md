# WebSocket 重连问题修复

## 🐛 问题描述

**现象**：
- 第一次进入实时执法页面，调度功能正常
- 返回后再次进入，显示"调度已开始"，但调度中心收不到推流
- App 端没有实际推流

**根本原因**：
1. **WebSocket 连接被断开** - 在页面退出时调用了 `webSocketService.disconnect()`
2. **服务实例被复用** - 使用 `Get.put()` 创建的服务是单例，第二次进入时复用了旧实例，但状态可能不正确
3. **消息监听器失效** - WebSocket 断开后，消息监听器也失效了

## ✅ 解决方案

### 方案选择
采用**方案2：每次重新连接 WebSocket**，因为 WebSocket 只在实时执法界面使用。

### 具体修改

#### 1. WebSocket 重连逻辑 (`websocket_controller_mixin.dart`)

```dart
/// 连接WebSocket
Future<void> connectWebSocket() async {
  try {
    // 如果已经连接，先断开
    if (webSocketService.isConnected.value) {
      print('[WebSocketMixin] 检测到已有连接，先断开...');
      webSocketService.disconnect();
      await Future.delayed(const Duration(milliseconds: 500));
    }

    // ... 重新连接逻辑
  } catch (e) {
    print('[WebSocketMixin] WebSocket连接失败: $e');
  }
}
```

**关键点**：
- 每次连接前先检查是否已有连接
- 如果有旧连接，先断开并等待 500ms
- 确保每次都是全新的连接

#### 2. 服务实例清理 (`realtime_enforcement_controller.dart`)

```dart
void _cleanup() {
  // ... 清理各个模块的资源
  
  // 删除服务实例，确保下次进入时重新创建
  print('[Controller] 删除服务实例...');
  Get.delete<AudioRecorderService>(force: true);
  Get.delete<FileStorageService>(force: true);
  Get.delete<WebSocketService>(force: true);
  Get.delete<EnforcementSessionService>(force: true);
  Get.delete<FileUploadService>(force: true);
  Get.delete<RtmpStreamingService>(force: true);
  Get.delete<AudioPlayerService>(force: true);
  Get.delete<AudioModeService>(force: true);
  Get.delete<VoiceAnnouncementService>(force: true);
}
```

**关键点**：
- 使用 `Get.delete<T>(force: true)` 强制删除服务实例
- 确保下次进入时会创建全新的服务实例
- 避免旧实例的状态污染

## 🔄 完整流程

### 第一次进入页面
1. `onInit()` 被调用
2. 创建所有服务实例（`Get.put()`）
3. 连接 WebSocket
4. 注册消息监听器
5. 接收调度指令 ✅

### 退出页面
1. `onClose()` 被调用
2. 清理各模块资源
3. 断开 WebSocket 连接
4. **删除所有服务实例** ⭐

### 第二次进入页面
1. `onInit()` 被调用
2. **重新创建所有服务实例**（因为旧实例已删除）⭐
3. **重新连接 WebSocket**（检测到旧连接会先断开）⭐
4. **重新注册消息监听器** ⭐
5. 接收调度指令 ✅

## 📊 修改文件清单

1. `websocket_controller_mixin.dart`
   - 修改 `connectWebSocket()` 方法，添加重连前的断开逻辑
   - 简化 `disposeWebSocket()` 方法

2. `realtime_enforcement_controller.dart`
   - 修改 `_cleanup()` 方法，添加服务实例删除逻辑

## 🧪 测试要点

测试以下场景：

1. **基本流程**
   - ✅ 第一次进入 → 调度 → 退出
   - ✅ 第二次进入 → 调度 → 退出
   - ✅ 第三次进入 → 调度 → 退出

2. **快速进出**
   - ✅ 快速进入退出多次
   - ✅ 确保 WebSocket 连接状态正确

3. **调度功能**
   - ✅ 推流启动/停止
   - ✅ 对讲启动/停止
   - ✅ 拍照/录像指令
   - ✅ GPS 上报

4. **异常场景**
   - ✅ 网络断开后重连
   - ✅ 应用前后台切换
   - ✅ 权限被拒绝后重新进入

## 💡 为什么不保持 WebSocket 连接？

虽然保持全局 WebSocket 连接是常见做法，但在这个场景下选择断开连接的原因：

1. **业务需求** - WebSocket 只在实时执法界面使用
2. **资源管理** - 避免后台保持不必要的连接
3. **状态清晰** - 每次进入都是全新状态，避免状态污染
4. **调试方便** - 问题更容易定位和重现

## 🔍 调试日志

关键日志标识：

```
[WebSocketMixin] 检测到已有连接，先断开...
[WebSocketMixin] 开始连接WebSocket
[WebSocketMixin] ✅ WebSocket已连接
[Controller] 删除服务实例...
[WebSocketMixin] ✅ WebSocket已断开
```

## 📅 修复日期

2024-XX-XX

## 👤 修复人员

Kiro AI Assistant
