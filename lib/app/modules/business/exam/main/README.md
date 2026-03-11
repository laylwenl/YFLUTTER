# 考试系统主容器

## 概述
`ExamMainView` 是考试系统的主容器，使用 `IndexedStack` 管理三个子页面的导航，避免页面切换时的闪烁和重建。

## 架构
- `ExamMainView`: 主容器视图，包含 IndexedStack 和共享的底部导航栏
- `ExamMainController`: 管理底部导航的当前索引
- `ExamMainBinding`: 同时初始化三个子页面的控制器

## 子页面
1. **课程页面** (`course`): 课程学习、通知公告
2. **考试页面** (`test`): 考试列表、考试记录
3. **我的页面** (`profile`): 个人信息、学习统计

## 优势
- 使用 `IndexedStack` 保持页面状态，切换时不重建
- 共用一个底部导航栏，避免闪烁
- 三个子页面的控制器在主容器初始化时一次性创建，提升性能
