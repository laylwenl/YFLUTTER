# 对讲功能修复 - 快速开始

## 🎯 问题
- 对讲时手机听到回声（自己的声音）
- 对讲时电脑听不到手机声音

## ✅ 解决方案
启用 Android 系统级回声消除（AEC）

## 🚀 快速编译和测试

### 一键编译安装
```bash
cd food-app-flutter
./scripts/build_and_test_intercom.sh
```

### 测试步骤
1. 打开应用 → 实时执法页面
2. 点击"开始推流"
3. 电脑端（调度中心）点击"对讲"
4. 测试：
   - 手机说话 → 电脑能听到 ✅
   - 电脑说话 → 手机能听到（无回声）✅

### 查看日志
```bash
adb logcat | grep -E "AudioMode|对讲"
```

应该看到：
```
[AudioMode] ✅ 对讲模式已启用（AEC已激活）
[AudioModeManager] - 系统 AEC: 自动启用
```

## 📖 详细文档

- 🇨🇳 中文说明：`对讲功能修复说明.md`
- 🔧 技术方案：`INTERCOM_AUDIO_ISSUE_FIX.md`
- 🧪 测试指南：`INTERCOM_TEST_GUIDE.md`
- 📊 前后对比：`BEFORE_AFTER_COMPARISON.md`
- ✅ 修改清单：`CHANGES_CHECKLIST.md`

## ⚠️ 注意事项

1. 音量建议保持在 70-80%（过大可能影响 AEC）
2. 确认使用扬声器播放（不是听筒）
3. 需要稳定的网络环境

## 🆘 如果还有问题

查看日志并检查：
1. 是否显示 "MODE_IN_COMMUNICATION"
2. 是否显示 "扬声器: 已启用"
3. 推流是否正常
4. 麦克风权限是否授予

---

**快速联系**：查看详细文档或提供日志反馈
