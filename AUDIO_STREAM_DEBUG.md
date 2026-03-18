# 对讲音频流问题诊断

## 问题现象
电脑说话，手机听不到声音

## 可能的原因

### 1. 音频流 URL 不正确
- 服务端返回的 URL 可能不包含音频
- URL 格式不对
- URL 过期或无效

### 2. 音频流没有音频轨道
- 电脑端推流时只推了视频，没有音频
- 服务端转码时丢失了音频

### 3. 播放器配置问题
- ExoPlayer 没有正确解析音频
- 音频被静音
- 音频输出设备不对

## 诊断步骤

### 步骤1：检查服务端返回的 URL

在手机端添加详细日志，查看 START_TALK 消息的完整内容：

```dart
// realtime_enforcement_controller.dart
print('[Controller] ========== 收到对讲指令 ==========');
print('[Controller] 完整消息: ${message.toString()}');
print('[Controller] data: ${data.toString()}');
print('[Controller] urls: ${urls.toString()}');
print('[Controller] 最终URL: $selectedPullUrl');
```

**查看日志**：
```bash
adb logcat | grep "对讲指令\|对讲URLs\|最终URL"
```

**检查点**：
- [ ] URL 是否存在
- [ ] URL 格式是否正确（http://xxx.flv 或 http://xxx.m3u8）
- [ ] URL 是否可访问

### 步骤2：测试 URL 是否有音频

使用 VLC 或 ffplay 测试 URL：

```bash
# 使用 ffplay 测试（需要安装 ffmpeg）
ffplay "http://your-stream-url.flv"

# 使用 VLC 测试
vlc "http://your-stream-url.flv"
```

**检查点**：
- [ ] 能否播放
- [ ] 是否有音频
- [ ] 音频是否是电脑端的麦克风声音

### 步骤3：检查电脑端推流配置

查看电脑端（调度中心）的推流代码：

```typescript
// voiceIntercomUtils.ts
navigator.mediaDevices.getUserMedia({
  audio: {
    echoCancellation: true,
    noiseSuppression: true,
    autoGainControl: true
  },
  video: false  // ✅ 确认只推音频
})
```

**检查点**：
- [ ] 电脑麦克风权限是否授予
- [ ] WebRTC 连接是否成功
- [ ] 音频轨道是否正常

### 步骤4：检查服务端转码

对讲流程：
```
电脑麦克风 → WebRTC推流 → 流媒体服务器 → HTTP-FLV/HLS → 手机播放
```

**可能的问题**：
1. 流媒体服务器没有正确转码音频
2. 服务器配置只转发视频，不转发音频
3. 音频编码格式不兼容

**检查方法**：
```bash
# 使用 ffprobe 检查流信息
ffprobe "http://your-stream-url.flv"

# 查看是否有音频流
# 应该看到：Stream #0:1: Audio: aac, 44100 Hz, stereo
```

### 步骤5：检查手机端播放器

添加更详细的播放器日志：

```kotlin
// AudioStreamPlayer.kt
override fun onTracksChanged(tracks: Tracks) {
    android.util.Log.d(TAG, "========== 音轨信息 ==========")
    for (i in 0 until tracks.groups.size) {
        val group = tracks.groups[i]
        android.util.Log.d(TAG, "Track Group $i:")
        android.util.Log.d(TAG, "  Type: ${group.type}")
        android.util.Log.d(TAG, "  Length: ${group.length}")
        for (j in 0 until group.length) {
            val format = group.getTrackFormat(j)
            android.util.Log.d(TAG, "  Track $j: ${format.sampleMimeType}")
        }
    }
}
```

## 快速诊断命令

### 1. 查看完整的对讲消息
```bash
adb logcat | grep -A 20 "收到对讲指令"
```

### 2. 查看播放器状态
```bash
adb logcat | grep "AudioStreamPlayer\|ExoPlayer"
```

### 3. 查看音频焦点
```bash
adb logcat | grep "音频焦点\|AudioFocus"
```

### 4. 查看音频模式
```bash
adb logcat | grep "AudioMode\|MODE_IN_COMMUNICATION"
```

## 可能的解决方案

### 方案1：URL 字段不对
如果服务端返回的 URL 字段名不是 `flv`、`hls`、`rtmp`，需要修改代码：

```dart
// 添加更多 URL 字段尝试
else if (urls['pull_url'] != null) {
  selectedPullUrlData = urls['pull_url'];
}
else if (urls['audio_url'] != null) {
  selectedPullUrlData = urls['audio_url'];
}
```

### 方案2：音频流需要单独的 URL
如果对讲音频流和视频流是分开的，可能需要：

```dart
// 查找专门的音频流 URL
if (urls['audio_flv'] != null) {
  selectedPullUrlData = urls['audio_flv'];
}
```

### 方案3：使用 WebRTC 接收
如果服务端只支持 WebRTC，手机端也需要改用 WebRTC：

```dart
// 需要集成 flutter_webrtc 插件
// 接收 WebRTC 音频流
```

## 下一步

1. **先查看日志**，确认收到的 URL 是什么
2. **测试 URL**，确认是否有音频
3. **根据结果**，选择对应的解决方案

## 临时测试方案

在手机端添加测试代码，打印完整的消息内容：

```dart
void _handleStartTalk(Map<String, dynamic> message) async {
  // 添加这行，打印完整消息
  print('[Controller] 🔍 完整消息JSON: ${jsonEncode(message)}');
  
  final data = message['data'] as Map<String, dynamic>?;
  if (data != null) {
    print('[Controller] 🔍 完整data JSON: ${jsonEncode(data)}');
  }
  
  final urls = data?['urls'] as Map<String, dynamic>?;
  if (urls != null) {
    print('[Controller] 🔍 完整urls JSON: ${jsonEncode(urls)}');
    print('[Controller] 🔍 urls的所有key: ${urls.keys.toList()}');
  }
  
  // ... 原有代码
}
```

然后查看日志，找到真正的音频流 URL。
