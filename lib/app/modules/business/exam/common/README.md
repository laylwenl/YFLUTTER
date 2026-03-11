# 学习进度管理公共逻辑

## LearningProgressMixin

这个 mixin 提供了文档学习和视频学习的公共进度跟踪逻辑。

### 功能特性

1. **进度计算**
   - 当前章节进度：`(已学秒数 / 总秒数) * 100`
   - 整体课程进度：所有章节的加权平均

2. **时长统计**
   - 基础秒数：从服务器获取的已学时长
   - 实时秒数：当前会话的学习时长
   - 总秒数：基础秒数 + 实时秒数

3. **自动同步**
   - 每 10 秒自动同步一次进度
   - 进度增长 ≥10% 时同步
   - 进度达到 100% 时立即同步
   - 退出时强制同步

4. **POST/PUT 策略**
   - 优先使用 PUT（如果有 learningStartTime）
   - PUT 失败则尝试 POST
   - POST 失败则尝试 PUT

### 使用方式

```dart
class YourController extends GetxController with LearningProgressMixin {
  // 你的特定逻辑
}
```

### 提供的属性和方法

#### 属性
- `courseId`: 课程 ID
- `courseDetail`: 课程详情
- `currentChapterIndex`: 当前章节索引
- `currentLearnedSeconds`: 当前已学秒数
- `currentChapterProgress`: 当前章节进度
- `overallProgress`: 整体进度

#### 方法
- `initializeBaseSeconds()`: 初始化基础秒数
- `startProgressTimer()`: 启动进度计时器
- `stopProgressTimer()`: 停止进度计时器
- `syncLearningProgress()`: 同步学习进度
- `updateOnExit()`: 退出时更新
- `formatDuration()`: 格式化时长
- `isChapterUnlocked()`: 判断章节是否解锁
- `selectInitialChapter()`: 选择初始章节

### 使用示例

#### DocumentLearnController
```dart
class DocumentLearnController extends GetxController with LearningProgressMixin {
  @override
  void onInit() {
    super.onInit();
    // 初始化课程数据
    initializeBaseSeconds();
    // 启动计时器
    startProgressTimer();
  }

  @override
  void onClose() {
    stopProgressTimer();
    updateOnExit();
    super.onClose();
  }
}
```

#### VideoLearnController
```dart
class VideoLearnController extends GetxController with LearningProgressMixin {
  @override
  void onInit() {
    super.onInit();
    // 初始化课程数据
    initializeBaseSeconds();
    // 启动计时器
    startProgressTimer();
  }

  @override
  void onClose() {
    stopProgressTimer();
    updateOnExit();
    super.onClose();
  }
}
```

### 注意事项

1. 必须在 `onInit` 中调用 `initializeBaseSeconds()`
2. 必须在 `onClose` 中调用 `stopProgressTimer()` 和 `updateOnExit()`
3. 切换章节时需要重新调用 `initializeBaseSeconds()`
4. 进度同步是异步的，需要等待完成后再返回上一页
