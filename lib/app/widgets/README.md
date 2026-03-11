# Widgets 公共组件目录

本目录包含项目中所有可复用的公共组件。每个组件都有独立的目录和文档说明。

## 已重构组件（有独立目录和README）

### 1. image_preview - 图片预览组件
- 路径: `lib/app/widgets/image_preview/`
- 功能: 全屏图片预览，支持缩放、拖拽
- 文档: [README.md](./image_preview/README.md)

### 2. common_search_bar - 通用搜索框
- 路径: `lib/app/widgets/common_search_bar/`
- 功能: 通用搜索框，支持自定义样式
- 文档: [README.md](./common_search_bar/README.md)

### 3. section_title - 区块标题
- 路径: `lib/app/widgets/section_title/`
- 功能: 带下划线装饰的区块标题
- 文档: [README.md](./section_title/README.md)

### 4. common_bottom_nav - 底部导航栏
- 路径: `lib/app/widgets/common_bottom_nav/`
- 功能: 通用底部导航栏
- 文档: [README.md](./common_bottom_nav/README.md)

### 5. common_card - 通用卡片
- 路径: `lib/app/widgets/common_card/`
- 功能: 通用卡片容器
- 文档: [README.md](./common_card/README.md)

### 6. common_list_view - 通用列表视图
- 路径: `lib/app/widgets/common_list_view/`
- 功能: 支持下拉刷新、上拉加载的列表
- 文档: [README.md](./common_list_view/README.md)

### 7. common_network_image - 网络图片组件
- 路径: `lib/app/widgets/common_network_image/`
- 功能: 网络图片加载和缓存
- 文档: [README.md](./common_network_image/README.md)

### 8. common_popup_menu - 弹出菜单
- 路径: `lib/app/widgets/common_popup_menu/`
- 功能: 通用弹出菜单
- 文档: [README.md](./common_popup_menu/README.md)

### 9. safe_scaffold - 安全脚手架
- 路径: `lib/app/widgets/safe_scaffold/`
- 功能: 自动处理安全区域的脚手架
- 文档: [README.md](./safe_scaffold/README.md)

### 10. common_calendar - 日历组件
- 路径: `lib/app/widgets/common_calendar/`
- 功能: 日历选择器

### 11. common_date_picker - 日期选择器
- 路径: `lib/app/widgets/common_date_picker/`
- 功能: 日期时间选择器

### 12. common_form - 表单组件
- 路径: `lib/app/widgets/common_form/`
- 功能: 通用表单组件

### 13. common_picker - 选择器
- 路径: `lib/app/widgets/common_picker/`
- 功能: 通用选择器

### 14. common_selector - 通用选择器
- 路径: `lib/app/widgets/common_selector/`
- 功能: 带搜索的选择器

### 15. header_weather - 天气头部
- 路径: `lib/app/widgets/header_weather/`
- 功能: 天气信息展示

## 待重构组件（单文件，需要创建目录）

所有单文件组件已完成重构！✅

## 使用规范

1. 每个组件应有独立的目录
2. 目录结构：
   ```
   component_name/
   ├── component_name.dart  # 组件实现
   └── README.md            # 组件文档
   ```
3. README.md 应包含：
   - 功能说明
   - 依赖说明（如果有）
   - 使用方法
   - 参数说明
   - 功能特性
   - 示例代码

## 引用方式

### 方式一：统一导出（推荐）

使用 `index.dart` 统一导出所有组件，一次导入即可使用所有组件：

```dart
// 推荐：使用统一导出
import 'package:your_app/app/widgets/index.dart';

// 然后可以直接使用所有组件
ImagePreview(imageUrl: '...');
CommonSearchBar(hintText: '...');
SectionTitle(title: '...');
CommonCard(child: ...);
```

### 方式二：按需导入

如果只需要使用个别组件，可以按需导入：

```dart
// 按需导入单个组件
import 'package:your_app/app/widgets/image_preview/image_preview.dart';
import 'package:your_app/app/widgets/common_search_bar/common_search_bar.dart';
```

### 错误的引用方式

```dart
// ❌ 错误：直接引用文件（旧的单文件方式）
import 'package:your_app/app/widgets/image_preview.dart';
import 'package:your_app/app/widgets/common_search_bar.dart';
```

## 统一导出的优势

1. **简化导入**：一次导入即可使用所有组件，无需记住每个组件的具体路径
2. **减少代码**：避免在每个文件中写多个 import 语句
3. **易于维护**：组件路径变更时只需修改 index.dart
4. **更好的开发体验**：IDE 自动补全更友好
