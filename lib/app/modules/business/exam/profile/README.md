# 考试系统 - 我的页面

## 功能说明

考试系统的个人中心页面，展示用户的学习统计、最近学习课程和考试情况。

## 页面结构

### 1. 个人信息卡片
- 用户头像
- 用户名称
- 昵称/真实姓名

### 2. 学习统计卡片
- 课程学习统计
  - 总课程数
  - 学习中的课程数
  - 已完成的课程数
- 考试情况统计
  - 待参加考试数
  - 已参加考试数
- 学习进度条
  - 课程完成进度
  - 考试完成进度

### 3. 最近学习卡片
- 课程名称
- 学习进度
- 学习时长
- 最后学习时间

### 4. 考试情况卡片
- 考试列表（显示前2条）
- 考试名称
- 发布时间
- 操作按钮（开始考试/继续考试/查看成绩）

## 接口说明

### 1. 获取学习统计
- 接口：`GET /exam/user/statistics`
- 返回：
  - totalCourses: 总课程数
  - learningCourses: 学习中的课程数
  - completedCourses: 已完成的课程数
  - pendingExams: 待参加考试数
  - completedExams: 已参加考试数

### 2. 获取最近学习的课程
- 接口：`GET /exam/user/course/last`
- 返回：最近学习的课程信息

### 3. 获取考试列表
- 接口：`GET /exam/user-exam/list`
- 参数：
  - pageNum: 页码
  - pageSize: 每页数量
- 返回：考试列表

## 技术特点

- 使用 GetX 状态管理
- 使用 Bruno 组件库
- 响应式布局设计
- 下拉刷新功能
- 与 uni-app 项目保持一致的设计风格

## 使用的组件

### Bruno 组件
- BrnSmallMainButton: 小型主按钮

### 自定义组件
- CommonCard: 通用卡片组件
- ExamBottomNav: 考试系统底部导航栏

## 设计优化

相比 uni-app 版本，Flutter 版本进行了以下优化：

1. 更清晰的卡片布局
2. 更现代的配色方案
3. 更好的视觉层次
4. 更流畅的交互体验
5. 使用 Bruno 组件库统一风格

## 路由配置

需要在路由配置中添加：

```dart
GetPage(
  name: '/exam/profile',
  page: () => const ExamProfileView(),
  binding: ExamProfileBinding(),
),
```

## 相关文件

- Controller: `controllers/exam_profile_controller.dart`
- View: `views/exam_profile_view.dart`
- Binding: `bindings/exam_profile_binding.dart`
- Models: 
  - `lib/app/data/models/exam/exam_statistics_model.dart`
  - `lib/app/data/models/exam/exam_list_model.dart`
