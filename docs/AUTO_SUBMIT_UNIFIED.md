# 统一的自动提交逻辑

## 📋 概述

为了确保进入后台、断网、关机等所有异常退出场景都能正确提交答卷，我们实现了统一的自动提交方法 `_performAutoSubmit()`。

---

## 🔄 自动提交触发场景

### 1. 应用进入后台 (3秒后)
```dart
void _handleAppToBackground() {
  // ...
  _scheduleAutoSubmit();  // 延迟3秒后调用 _doAutoSubmit()
}

void _doAutoSubmit() {
  _autoSubmitCompleted = true;
  _performAutoSubmit('后台超时');  // 统一方法
}
```

### 2. 页面销毁 (立即)
```dart
@override
void onClose() {
  if (!_hasAutoSubmitted && examIdInt.value > 0 && paperIdInt.value > 0) {
    Future.microtask(() async {
      await _performAutoSubmit('页面销毁');  // 统一方法
    });
  }
  // ...
}
```

### 3. 倒计时结束 (立即)
```dart
void _startTimer() {
  Timer.periodic(Duration(seconds: 1), (timer) {
    if (_remainingSeconds.value <= 0) {
      _handleTimeoutSubmit();
    }
  });
}

void _handleTimeoutSubmit() {
  _performAutoSubmit('倒计时结束');  // 统一方法
}
```

### 4. 返回按钮 (确认后)
```dart
Future<bool> handleBackPress() async {
  // 显示确认弹窗
  if (result) {
    await submitPaper();  // 直接调用，不通过 _performAutoSubmit
    return true;
  }
  return false;
}
```

### 5. 手动交卷 (确认后)
```dart
void handleSubmit() {
  // 显示确认弹窗
  if (confirmed) {
    submitPaper();  // 直接调用，不通过 _performAutoSubmit
  }
}
```

---

## 🎯 统一的自动提交方法

### 方法签名
```dart
Future<void> _performAutoSubmit(String reason) async {
  if (hasSubmitted) return;
  
  try {
    recordAbnormalBehavior('auto_submit', '自动提交: $reason');
    await submitPaper();
  } catch (e) {
    // 提交失败时保存待提交状态，下次进入时重试
    await _savePendingSubmit();
    print('❌ 自动提交失败 ($reason): $e');
  }
}
```

### 功能说明
1. **防止重复提交**: 检查 `hasSubmitted` 标志
2. **记录异常行为**: 添加自动提交的原因到异常行为列表
3. **调用提交方法**: 执行 `submitPaper()`
4. **失败重试**: 提交失败时保存待提交状态，下次进入时自动重试

---

## 📊 提交流程图

```
┌─────────────────────────────────────────────────────────┐
│                    自动提交触发                          │
└─────────────────────────────────────────────────────────┘
                          │
                          ▼
        ┌─────────────────────────────────────┐
        │  _performAutoSubmit(reason)         │
        └─────────────────────────────────────┘
                          │
                          ▼
        ┌─────────────────────────────────────┐
        │  检查 hasSubmitted 标志              │
        │  (已提交则返回)                      │
        └─────────────────────────────────────┘
                          │
                          ▼
        ┌─────────────────────────────────────┐
        │  recordAbnormalBehavior()           │
        │  (记录异常行为)                      │
        └─────────────────────────────────────┘
                          │
                          ▼
        ┌─────────────────────────────────────┐
        │  submitPaper()                      │
        │  (执行提交)                          │
        └─────────────────────────────────────┘
                          │
                ┌─────────┴─────────┐
                ▼                   ▼
        ┌──────────────┐    ┌──────────────┐
        │  成功        │    │  失败        │
        │  清除状态    │    │  保存待提交  │
        │  返回        │    │  记录日志    │
        └──────────────┘    └──────────────┘
```

---

## 🔍 异常行为记录

### 记录的异常行为类型
- `auto_submit` - 自动提交（包含原因）
- `background` - 应用进入后台
- `disconnect` - 网络断开
- `reconnect` - 网络恢复

### 示例
```dart
recordAbnormalBehavior('auto_submit', '自动提交: 后台超时');
recordAbnormalBehavior('auto_submit', '自动提交: 页面销毁');
recordAbnormalBehavior('auto_submit', '自动提交: 倒计时结束');
```

---

## 💾 待提交状态恢复

### 保存待提交状态
```dart
Future<void> _savePendingSubmit() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setInt('pending_exam_id', examId);
  await prefs.setInt('pending_paper_id', paperId);
  await prefs.setString('pending_background_time', DateTime.now().toIso8601String());
}
```

### 检查并恢复待提交状态
```dart
Future<void> checkPendingSubmit() async {
  final prefs = await SharedPreferences.getInstance();
  final pendingExamId = prefs.getInt('pending_exam_id');
  
  if (pendingExamId != null && pendingExamId > 0) {
    // 检查是否需要恢复提交
    try {
      await submitPaper();
      // 清除待提交状态
      await prefs.remove('pending_exam_id');
    } catch (e) {
      // 提交失败，保留待提交状态
    }
  }
}
```

---

## ✅ 验证清单

### 代码检查
- [ ] 所有自动提交都使用 `_performAutoSubmit()` 方法
- [ ] 异常行为都被正确记录
- [ ] 待提交状态被正确保存和恢复
- [ ] 防止重复提交的逻辑正确

### 测试场景
- [ ] 应用进入后台 3 秒后自动提交
- [ ] 页面销毁时立即自动提交
- [ ] 倒计时结束时自动提交
- [ ] 返回按钮确认后提交
- [ ] 手动交卷按钮确认后提交
- [ ] 提交失败时保存待提交状态
- [ ] 下次进入时恢复待提交状态

---

## 🐛 常见问题

### Q: 为什么要统一自动提交方法？
A: 确保所有异常退出场景都有一致的处理逻辑，包括：
- 防止重复提交
- 记录异常行为
- 失败重试机制
- 待提交状态恢复

### Q: 返回按钮和手动交卷为什么不用 `_performAutoSubmit()`？
A: 因为这两个是用户主动操作，不属于异常退出，所以直接调用 `submitPaper()` 即可。

### Q: 提交失败时会发生什么？
A: 
1. 异常被捕获
2. 待提交状态被保存到本地
3. 错误被记录到日志
4. 下次进入答题页时自动检查并重试

### Q: 如何确保不会重复提交？
A: 通过 `_hasAutoSubmitted` 标志和 `hasSubmitted` 属性来防止重复提交。

---

## 📝 相关文件

- `exam_lifecycle_mixin.dart` - 生命周期管理和自动提交逻辑
- `exam_paper_controller.dart` - 答题页面控制器
- `exam_provider.dart` - 数据提供者

---

**更新日期**: 2024-03-10
**状态**: ✅ 完成
