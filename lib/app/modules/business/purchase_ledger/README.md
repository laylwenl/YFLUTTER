# 进货台账功能说明

## 功能概述

进货台账是企业侧的核心功能模块，用于记录和管理食品采购信息。支持进货台账的新增、修改、删除、查询等操作。

## 项目结构

```
lib/app/modules/business/purchase_ledger/
├── bindings/
│   ├── purchase_ledger_binding.dart      # 列表页绑定
│   ├── purchase_detail_binding.dart      # 详情页绑定
│   └── purchase_add_binding.dart         # 新增/修改页绑定
├── controllers/
│   ├── purchase_ledger_controller.dart   # 列表页控制器
│   ├── purchase_detail_controller.dart   # 详情页控制器
│   └── purchase_add_controller.dart      # 新增/修改页控制器
├── views/
│   ├── purchase_ledger_view.dart         # 列表页视图
│   ├── purchase_detail_view.dart         # 详情页视图
│   └── purchase_add_view.dart            # 新增/修改页视图
└── README.md                             # 功能说明文档
```

## 主要功能

### 1. 进货台账列表 (PurchaseLedgerView)

- **搜索功能**: 支持按供应商名称搜索
- **分页加载**: 支持下拉刷新和上拉加载更多
- **卡片展示**: 使用通用卡片组件展示进货台账信息
- **新增入口**: 右上角新增按钮快速创建进货台账

### 2. 进货台账详情 (PurchaseDetailView)

- **详细信息展示**: 展示进货台账的完整信息
- **操作菜单**: 支持修改和删除操作
- **图片展示**: 展示相关图片附件

### 3. 进货台账新增/修改 (PurchaseAddView)

- **食品信息**: 选择食品后自动填充食品相关信息
- **供应商信息**: 根据食品自动加载供应商列表
- **进货台账信息**: 填写采购日期、数量、验收结果等信息
- **图片上传**: 支持上传相关图片（最多8张）
- **表单验证**: 必填项验证和数据格式验证

## 数据模型

### PurchaseModel

```dart
class PurchaseModel {
  final int? id;                      // 进货台账ID
  final String? supplierName;         // 供应商名称
  final int? supplierId;              // 供应商ID
  final String? supplierPhone;        // 供应商电话
  final String? foodName;             // 食品名称
  final int? foodId;                  // 食品ID
  final String? foodCode;             // 食品编码
  final String? purchaseDate;         // 采购日期
  final double? quantity;             // 采购数量
  final String? unit;                 // 单位
  final String? voucherType;          // 采购凭证类型
  final String? voucherNumber;        // 采购凭证编号
  final String? batchNumber;          // 生产批号
  final String? productionDate;       // 生产日期
  final String? expiryDate;           // 保质期至
  final String? specification;        // 规格型号
  final String? manufacturer;         // 生产厂家
  final String? inspector;            // 验收人
  final String? inspectionReport;     // 验收结果
  final String? storageConditions;    // 存储条件
  final String? remark;               // 备注
  final List<Attachment>? attachments; // 附件列表
}
```

## API 接口

### 列表查询
- **接口**: `GET /trace/purchase/ledger/list`
- **参数**: pageNum, pageSize, supplierName

### 详情查询
- **接口**: `GET /trace/purchase/ledger/{id}`

### 新增
- **接口**: `POST /trace/purchase/ledger`

### 修改
- **接口**: `PUT /trace/purchase/ledger`

### 删除
- **接口**: `DELETE /trace/purchase/ledger/{id}`

## 字典类型

进货台账使用以下字典类型：

- **VOUCHER_TYPE**: 采购凭证类型
- **ACCEPT_RESULT**: 验收结果

## 使用示例

### 进入进货台账列表

```dart
Get.toNamed(Routes.PURCHASE_LEDGER);
```

### 新增进货台账

```dart
Get.toNamed(Routes.PURCHASE_ADD);
```

### 修改进货台账

```dart
Get.toNamed(Routes.PURCHASE_ADD, arguments: purchaseId);
```

### 查看进货台账详情

```dart
Get.toNamed(Routes.PURCHASE_DETAIL, arguments: purchaseId);
```

## 依赖组件

- **CommonCard**: 通用卡片组件
- **CommonListView**: 通用列表组件
- **CommonSearchBar**: 通用搜索框组件
- **CommonFormItem**: 通用表单项组件
- **CommonDatePicker**: 通用日期选择器
- **CommonSinglePicker**: 通用单选选择器
- **CommonSelector**: 通用选择器页面
- **SectionTitle**: 区域标题组件

## 注意事项

1. 进货台账功能仅在企业侧可用
2. 选择食品后会自动加载该食品的供应商列表
3. 如果食品没有供应商，则为自产食品，供应商字段自动禁用
4. 采购数量必须大于0
5. 图片上传最多支持8张
6. 表单提交前会进行必填项验证

## 开发计划

- [x] 进货台账列表页面
- [x] 进货台账详情页面
- [x] 进货台账新增/修改页面
- [x] 路由配置
- [x] 数据模型更新
- [x] 字典类型配置
- [ ] 图片上传功能完善
- [ ] 根据食品ID查询供应商列表API对接
- [ ] 附件展示功能完善
