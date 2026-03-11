# 供应商档案模块

## 概述

供应商档案模块是一个完整的 CRUD 功能模块，用于管理供应商信息。该模块放置在 `shared` 目录下，供企业侧和监管侧共同使用。

## 功能特性

### 1. 供应商列表 (SupplierArchiveView)
- 显示所有供应商的列表
- 支持搜索功能（按供应商名称）
- 支持下拉刷新和上拉加载更多
- 显示供应商基本信息：名称、统一社会信用代码、联系人、联系电话、地址
- 点击卡片可进入详情页

### 2. 新增/修改供应商 (SupplierAddView)
- 支持新增和修改供应商信息
- 表单字段：
  - 供应商名称（必填）
  - 统一社会信用代码（必填，18位）
  - 联系人（必填）
  - 联系电话（必填）
  - 成立日期（必填，日期选择器）
  - 地址（必填，多行文本）
- 表单验证
- 保存成功后返回列表页并刷新

### 3. 供应商详情 (SupplierDetailView)
- 使用 TabBar 实现两个 Tab 切换：
  - **供应商信息 Tab**：显示供应商的基本信息和证照信息
  - **供应食材 Tab**：显示该供应商提供的所有食品列表
- 支持修改和删除操作（右上角菜单）
- 删除前有确认对话框

## 技术实现

### 目录结构

```
supplier_archive/
├── bindings/
│   ├── supplier_archive_binding.dart
│   ├── supplier_add_binding.dart
│   └── supplier_detail_binding.dart
├── controllers/
│   ├── supplier_archive_controller.dart
│   ├── supplier_add_controller.dart
│   └── supplier_detail_controller.dart
├── views/
│   ├── supplier_archive_view.dart
│   ├── supplier_add_view.dart
│   └── supplier_detail_view.dart
├── widgets/
│   ├── supplier_info_tab.dart
│   └── supplier_food_tab.dart
└── README.md
```

### 使用的组件

1. **公共组件**
   - `CommonCard`: 卡片组件
   - `CommonListView`: 列表组件（支持下拉刷新和上拉加载）
   - `CommonSearchBar`: 搜索栏组件
   - `CommonFormItem`: 表单项组件
   - `SectionTitle`: 章节标题组件

2. **Bruno 组件**
   - `BrnBigMainButton`: 大按钮
   - `BrnPopupListWindow`: 弹出菜单
   - `BrnDialogManager`: 对话框管理器

3. **Flutter 原生组件**
   - `TabBar` / `TabBarView`: Tab 切换
   - `DefaultTabController`: Tab 控制器

### 数据模型

使用 `SupplierModel` 数据模型，包含以下主要字段：
- `id`: 供应商ID
- `name`: 供应商名称
- `creditCode`: 统一社会信用代码
- `legalPersonName`: 联系人
- `contactNumber`: 联系电话
- `establishedAt`: 成立日期
- `businessAddress`: 地址
- `enterpriseStatus`: 企业状态
- `enterpriseType`: 企业类型（固定为 "2" 表示供应商）
- `certificates`: 证照信息

### 路由配置

```dart
// 路由路径
Routes.SUPPLIER_ARCHIVE = '/shared/supplier-archive'
Routes.SUPPLIER_DETAIL = '/shared/supplier-detail'
Routes.SUPPLIER_ADD = '/shared/supplier-add'
```

### API 接口

使用 `SupplierRepository` 调用以下接口：
- `getSupplierList`: 获取供应商列表
- `getSupplierDetail`: 获取供应商详情
- `createSupplier`: 创建供应商
- `updateSupplier`: 更新供应商
- `deleteSupplier`: 删除供应商

## 使用方式

### 1. 从首页进入

**企业侧首页**：
```dart
ModuleItem(
  iconClass: 'supplier',
  label: '供应商',
  description: '修改/删除供应商信息',
  iconColor: '#8b5cf6',
  path: Routes.SUPPLIER_ARCHIVE,
)
```

**监管侧首页**：
```dart
ModuleItem(
  icon: 'person',
  label: '供应商档案',
  path: '/shared/supplier-archive',
)
```

### 2. 编程式导航

```dart
// 进入供应商列表
Get.toNamed(Routes.SUPPLIER_ARCHIVE);

// 进入供应商详情
Get.toNamed(Routes.SUPPLIER_DETAIL, arguments: supplierId);

// 进入新增供应商
Get.toNamed(Routes.SUPPLIER_ADD);

// 进入修改供应商
Get.toNamed(Routes.SUPPLIER_ADD, arguments: supplierId);
```

## 注意事项

1. **字典数据**：企业状态字段使用字典类型 `ENTERPRISE_STATUS`，需要确保后端已配置该字典
2. **权限控制**：企业侧和监管侧都可以访问供应商档案，但可以根据需要添加权限控制
3. **数据验证**：统一社会信用代码必须为18位，联系电话支持手机号和座机号格式
4. **Tab 切换**：供应商详情页使用 Flutter 原生的 TabBar，而不是 Bruno 的 BrnTabBar
5. **食品列表**：供应食材 Tab 会显示该供应商提供的所有食品，点击可进入食品详情页

## 参考实现

本模块参考了以下实现：
- **uni 项目**：`food-sentry-app/src/pages/shared/supplier/`
- **食品档案模块**：`flutter-bruno-dio-main/lib/app/modules/shared/food_archive/`

## 后续优化

1. 添加证照信息的上传和识别功能
2. 添加供应商的评级和风险等级
3. 添加供应商的合作历史记录
4. 优化搜索功能，支持更多筛选条件
5. 添加供应商的统计分析功能
