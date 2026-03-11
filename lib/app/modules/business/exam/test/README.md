# 考试中心页面

## 功能说明

考试中心页面使用 TabBar 实现两个模块：

### Tab 1: 考试列表
- 显示所有可参加的考试
- 支持下拉刷新、上拉加载更多
- 显示考试信息：
  - 考试名称
  - 人员层级 · 难度等级
  - 考试状态按钮（去考试、考试中、阅卷中、次数已用完）
- 点击考试前会检查：
  - 考试次数是否已用完
  - 考试状态是否允许（只有未开始或已完成可以考试）
  - 用户学时是否达标（需≥40学时）

### Tab 2: 考试记录
- 搜索栏（按考试名称搜索）
- 显示历史考试记录
- 支持下拉刷新、上拉加载更多
- 显示记录信息：
  - 考试名称
  - 通过状态标签（已通过/未通过/未评）
  - 考试次数
  - 开始/结束时间
  - 耗时
  - 得分
- 点击"查看详情"按钮查看考试详情（待开发）

## 路由配置

路由路径：`/business/exam/test`

在 `app_routes.dart` 中定义：
```dart
static const EXAM_TEST = _Paths.EXAM_TEST;
```

在 `app_pages.dart` 中配置：
```dart
GetPage(
  name: _Paths.EXAM_TEST,
  page: () => const ExamTestView(),
  binding: ExamTestBinding(),
),
```

## API 接口

### 考试列表
- 接口：`GET /exam/user-exam/list`
- 参数：`pageNum`, `pageSize`
- 返回：考试列表数据

### 考试记录
- 接口：`GET /exam/user-exam/records`
- 参数：`pageNum`, `pageSize`, `examName`（可选）
- 返回：考试记录列表数据

### 用户学时
- 接口：`GET /exam/user/statistics/credits`
- 返回：用户当年累计学时

## 使用的组件

- `CommonListView` - 通用列表组件（支持下拉刷新、上拉加载）
- `CommonCard` - 通用卡片组件
- `CommonSearchBar` - 通用搜索栏组件
- `ExamBottomNav` - 考试模块底部导航
- `TabBar` / `TabBarView` - Flutter 原生 Tab 组件

## 数据模型

### ExamRecord
考试记录模型，包含：
- 考试基本信息（id, examId, paperId, examName）
- 考试次数（paperNo）
- 时间信息（startTime, endTime, duration）
- 成绩信息（score, passScore, isPass）

## 待开发功能

- 考试规则页面
- 考试答题页面
- 考试详情页面
