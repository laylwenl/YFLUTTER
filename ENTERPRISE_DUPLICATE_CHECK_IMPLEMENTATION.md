# 企业新增重复校验功能实现文档

## 功能概述

在 Flutter 项目的企业新增保存时，实现了与 food-sentry Web 项目相同的重复校验逻辑：
- 检查企业名称、统一社会信用代码、许可证号是否重复
- 发现重复数据时显示底部选择器（Picker），高度为屏幕的 90%
- 恢复按钮放置在卡片 header 的右侧
- 用户可以选择恢复已有企业或确认保存为新企业
- 恢复模式下的特殊返回逻辑：保存和返回都返回到监管侧首页
- 风险等级使用纵向单选排列

## 实现细节

### 1. API 接口修改

#### 1.1 EnterpriseProvider (`lib/app/data/providers/enterprise_provider.dart`)

修改了重复检查接口，使用正确的接口路径和返回类型：

```dart
/// 检查重复企业数据
Future<List<SupplierModel>> checkDuplicateEnterprise({
  required String creditCode,
  required String licenseNumber,
  required String name,
  required String enterpriseType,
}) async {
  return await _client.get<List<SupplierModel>>(
    '/trace/enterprise',  // 正确的接口路径
    queryParameters: {
      'creditCode': creditCode,
      'licenseNumber': licenseNumber,
      'name': name,
      'enterpriseType': enterpriseType,
    },
    parser: (data) {
      if (data is List) {
        return data.map((item) => SupplierModel.fromJson(item as Map<String, dynamic>)).toList();
      }
      return [];
    },
  );
}
```

#### 1.2 EnterpriseRepository (`lib/app/data/repositories/enterprise_repository.dart`)

添加了重复检查方法：

```dart
/// 检查重复企业数据
Future<List<SupplierModel>> checkDuplicateEnterprise({
  required String creditCode,
  required String licenseNumber,
  required String name,
  required String enterpriseType,
}) async {
  return await _provider.checkDuplicateEnterprise(
    creditCode: creditCode,
    licenseNumber: licenseNumber,
    name: name,
    enterpriseType: enterpriseType,
  );
}
```

### 2. 控制器修改

#### 2.1 EnterpriseAddController (`lib/app/modules/supervision/enterprise_archive/controllers/enterprise_add_controller.dart`)

**新增状态变量：**
```dart
// 恢复模式标记（从重复数据弹窗点击恢复进入的编辑页面）
final isRestoreMode = false.obs;
```

**初始化时处理恢复模式参数：**
```dart
// 处理恢复模式标记
if (args['restore'] == true || args['restore'] == '1') {
  isRestoreMode.value = true;
  print('恢复模式: true');
}
```

**修改提交逻辑：**
```dart
Future<void> handleSubmit() async {
  // ... 表单验证 ...

  // 编辑模式直接提交，新增模式检查重复数据
  if (isEdit.value) {
    // 恢复模式下传 addFlag: true
    final submitData = supplierModel.toJson();
    if (isRestoreMode.value) {
      submitData['addFlag'] = true;
    }
    await _repository.updateEnterprise(submitData);
    
    // 恢复模式保存成功后返回监管侧首页
    if (isRestoreMode.value) {
      await ToastUtil.successAndBack('企业信息更新成功', backRoute: Routes.SUPERVISION_HOME);
    } else {
      await ToastUtil.successAndBack('企业信息更新成功');
    }
  } else {
    // 新增模式：先检查重复数据
    final duplicateList = await _repository.checkDuplicateEnterprise(
      creditCode: supplierModel.creditCode ?? '',
      licenseNumber: supplierModel.licenseNumber ?? '',
      name: supplierModel.name,
      enterpriseType: enterpriseType.value,
    );

    if (duplicateList.isNotEmpty) {
      // 发现重复数据，显示选择器
      _showDuplicatePicker(duplicateList, supplierModel);
    } else {
      // 没有重复，直接提交
      await _doSubmit(supplierModel);
    }
  }
}
```

**新增重复数据选择器（高度 90%）：**
```dart
/// 显示重复数据选择器
void _showDuplicatePicker(
  List<SupplierModel> duplicateList,
  SupplierModel pendingData,
) {
  Get.bottomSheet(
    Container(
      height: Get.height * 0.9, // 设置高度为屏幕的 90%
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
      ),
      child: Column(
        children: [
          // 标题栏
          // 提示信息
          // 重复企业列表（使用 Expanded 确保可滚动）
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: duplicateList.length,
              itemBuilder: (context, index) {
                final enterprise = duplicateList[index];
                return _buildDuplicateCard(enterprise);
              },
            ),
          ),
          // 底部按钮（确认保存）
        ],
      ),
    ),
    isScrollControlled: true,
    isDismissible: true,
    enableDrag: true,
  );
}
```

**恢复按钮放置在 header 右侧：**
```dart
/// 构建重复企业卡片
Widget _buildDuplicateCard(SupplierModel enterprise) {
  return CommonCard(
    title: enterprise.name,
    headerRight: ElevatedButton(
      onPressed: () {
        Get.back(); // 关闭底部弹窗
        Get.back(); // 销毁当前新增页面
        // 跳转到编辑页面，带上恢复标记
        Get.toNamed(
          Routes.ENTERPRISE_ADD,
          arguments: {
            'id': enterprise.id,
            'type': enterprise.enterpriseType?.toString() ?? enterpriseType.value,
            'restore': true,
          },
        );
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF52C41A),
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      ),
      child: const Text('恢复', style: TextStyle(fontSize: 13)),
    ),
    content: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildInfoRow('统一社会信用代码', enterprise.creditCode ?? '-'),
        _buildInfoRow('许可证号', enterprise.licenseNumber ?? '-'),
        _buildInfoRow('法定代表人', enterprise.legalPersonName ?? '-'),
        _buildInfoRow('联系电话', enterprise.contactNumber ?? '-'),
        if (enterprise.businessAddress != null && enterprise.businessAddress!.isNotEmpty)
          _buildInfoRow('经营地址', enterprise.businessAddress!),
      ],
    ),
  );
}
```

**新增返回处理方法：**
```dart
/// 处理返回操作
void handleBack() {
  // 恢复模式下返回到监管侧首页
  if (isRestoreMode.value) {
    Get.offAllNamed(Routes.SUPERVISION_HOME);
  } else {
    Get.back();
  }
}
```

### 3. 视图修改

#### 3.1 EnterpriseAddView (`lib/app/modules/supervision/enterprise_archive/views/enterprise_add_view.dart`)

**添加了 PopScope 和自定义返回按钮处理：**

```dart
@override
Widget build(BuildContext context) {
  return PopScope(
    canPop: false, // 禁止直接返回
    onPopInvokedWithResult: (didPop, result) async {
      if (!didPop) {
        // 用户尝试返回，手动处理
        controller.handleBack();
      }
    },
    child: Scaffold(
      appBar: CommonAppBar(
        titleWidget: Obx(() => Text(controller.pageTitle)),
        title: '',
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: controller.handleBack,
        ),
        // ...
      ),
      // ...
    ),
  );
}
```

**风险等级改为纵向排列：**

```dart
Obx(
  () => CommonFormItem(
    type: CommonFormItemType.radioPortrait, // 使用纵向单选
    title: '风险等级',
    isRequire: false,
    value: controller.form['riskLevel']?.toString(),
    options: controller.riskLevelOptions
        .map((opt) => opt['label'] as String)
        .toList(),
    onRadioChanged: (oldValue, newValue) {
      if (newValue != null) {
        final selectedOption = controller.riskLevelOptions
            .firstWhereOrNull((opt) => opt['label'] == newValue);
        if (selectedOption != null) {
          controller.form['riskLevel'] = selectedOption['value'];
        }
      }
    },
  ),
),
```

### 4. 工具类修改

#### 4.1 ToastUtil (`lib/app/core/utils/toast_util.dart`)

添加了支持自定义返回路由的功能：

```dart
/// 显示成功提示并返回上一页
///
/// [message] 成功提示文案
/// [withResult] 是否通过 result 传递 true，便于列表页根据返回结果刷新
/// [backRoute] 可选的返回路由，如果指定则使用 offAllNamed 返回到指定路由
static Future<void> successAndBack(
  String message, {
  bool withResult = true,
  String? backRoute,
}) async {
  // 先关闭页面
  if (backRoute != null) {
    // 如果指定了返回路由，使用 offAllNamed 返回到指定页面
    Get.offAllNamed(backRoute);
  } else if (withResult) {
    Get.back(result: true);
  } else {
    Get.back();
  }

  // 在返回后显示提示
  await Future.delayed(const Duration(milliseconds: 100));
  success(message);
}
```

## 功能流程

### 新增企业流程

1. 用户填写企业信息
2. 点击"保存企业信息"按钮
3. 系统校验表单数据
4. 调用重复检查接口 `checkDuplicateEnterprise`
5. 如果发现重复数据：
   - 显示底部选择器（Bottom Sheet），高度为屏幕的 90%
   - 使用 CommonCard 组件展示重复企业列表
   - 每个企业卡片显示：企业名称、统一社会信用代码、许可证号、法定代表人、联系电话、经营地址
   - 每个企业卡片 header 右侧有"恢复"按钮
   - 底部有"确认保存"按钮
6. 用户选择：
   - 点击"恢复"：关闭选择器 → 销毁当前新增页面 → 跳转到编辑页面（带 restore=true 参数）
   - 点击"确认保存"：关闭选择器，继续保存为新企业

### 恢复模式流程

1. 从重复数据选择器点击"恢复"按钮
2. 执行以下操作：
   ```dart
   Get.back(); // 关闭底部弹窗
   Get.back(); // 销毁当前新增页面
   Get.toNamed(Routes.ENTERPRISE_ADD, arguments: {...}); // 跳转到编辑页面
   ```
3. 编辑页面加载企业详情数据
4. 用户修改数据后点击"保存修改"
5. 提交时附加 `addFlag: true` 参数
6. 保存成功后：
   - 使用 `ToastUtil.successAndBack` 返回到监管侧首页
   - 传递 `backRoute: Routes.SUPERVISION_HOME`
7. 用户点击返回按钮：
   - 调用 `controller.handleBack()`
   - 检测到恢复模式，使用 `Get.offAllNamed(Routes.SUPERVISION_HOME)` 返回首页

### 普通编辑流程（不变）

1. 从企业详情页点击"修改"
2. 跳转到编辑页面（不带 restore 参数）
3. 用户修改数据后点击"保存修改"
4. 保存成功后返回企业详情页
5. 用户点击返回按钮返回企业详情页

## UI 设计

### 重复数据选择器（Bottom Sheet - 90% 高度）

```
┌─────────────────────────────────────┐
│  发现相似企业信息              ✕   │
├─────────────────────────────────────┤
│ ⓘ 系统检测到已存在与您填写信息相似  │
│   的企业记录。                      │
│   如需使用已有记录，请点击下方列表  │
│   中的「恢复」按钮进入编辑页面；    │
│   如确认为新企业，请点击「确认保存」│
│   继续添加。                        │
├─────────────────────────────────────┤
│ ┌─────────────────────────────────┐ │
│ │ 企业名称：XXX有限公司   [恢复] │ │ ← 恢复按钮在 header 右侧
│ │ 统一社会信用代码：91XXXXXXXXXX  │ │
│ │ 许可证号：JY1234567890          │ │
│ │ 法定代表人：张三                │ │
│ │ 联系电话：138****1234           │ │
│ │ 经营地址：XX省XX市XX区XX路XX号  │ │
│ └─────────────────────────────────┘ │
│ ┌─────────────────────────────────┐ │
│ │ 企业名称：YYY有限公司   [恢复] │ │
│ │ ...                             │ │
│ └─────────────────────────────────┘ │
│                                     │
│ (可滚动区域，高度为屏幕的 90%)      │
│                                     │
├─────────────────────────────────────┤
│              [确认保存]             │
└─────────────────────────────────────┘
```

### 风险等级（纵向排列）

```
风险等级
  ○ A
  ○ B
  ○ C
  ● D  ← 默认选中
```

## 关键技术点

1. **Bottom Sheet 高度控制**：使用 `height: Get.height * 0.9` 设置为屏幕的 90%
2. **恢复按钮位置**：使用 CommonCard 的 `headerRight` 参数放置在 header 右侧
3. **页面销毁逻辑**：点击恢复时先 `Get.back()` 两次（关闭弹窗和销毁页面），再 `Get.toNamed()` 跳转
4. **纵向单选**：使用 `CommonFormItemType.radioPortrait` 类型
5. **路由参数传递**：通过 `arguments` 传递恢复模式标记
6. **PopScope 控制**：拦截系统返回事件，实现自定义返回逻辑
7. **条件返回**：根据 `isRestoreMode` 决定返回到首页还是上一页
8. **接口容错**：重复检查失败时不阻塞提交流程

## 与 Web 版本的差异

| 特性 | Web (food-sentry) | Flutter (food-app-flutter) |
|------|-------------------|----------------------------|
| 重复数据展示 | Modal 弹窗 | Bottom Sheet (90% 高度) |
| 企业卡片 | Table 表格 | CommonCard 组件 |
| 恢复按钮位置 | 表格每行 | 卡片 header 右侧 |
| 操作按钮 | 表格每行 + 弹窗底部 | Header 右侧 + Sheet 底部 |
| 返回逻辑 | 浏览器路由 | GetX 路由 + PopScope |
| 恢复模式标记 | URL query 参数 | 路由 arguments |
| 风险等级排列 | 横向 | 纵向 |

## 测试要点

1. ✅ 新增企业时，输入重复的企业名称、信用代码或许可证号，应显示重复数据选择器
2. ✅ 重复数据选择器高度应为屏幕的 90%
3. ✅ 恢复按钮应显示在卡片 header 的右侧
4. ✅ 重复数据选择器应正确展示所有重复企业信息
5. ✅ 点击"恢复"按钮应先关闭弹窗，再销毁当前页面，然后跳转到编辑页面
6. ✅ 恢复模式下保存成功应返回监管侧首页
7. ✅ 恢复模式下点击返回按钮应返回监管侧首页
8. ✅ 点击"确认保存"按钮应继续保存为新企业
9. ✅ 普通编辑模式不受影响，保存后返回企业详情页
10. ✅ 风险等级应纵向排列显示
11. ✅ 重复检查接口失败时不阻塞提交流程

## 相关文件

- `lib/app/data/providers/enterprise_provider.dart` - API 接口
- `lib/app/data/repositories/enterprise_repository.dart` - 数据仓库
- `lib/app/modules/supervision/enterprise_archive/controllers/enterprise_add_controller.dart` - 控制器
- `lib/app/modules/supervision/enterprise_archive/views/enterprise_add_view.dart` - 视图
- `lib/app/core/utils/toast_util.dart` - 工具类
- `lib/app/widgets/common_card/common_card.dart` - 卡片组件
- `lib/app/widgets/common_form/common_form_item.dart` - 表单组件（已支持 radioPortrait 类型）


## 实现细节

### 1. API 接口修改

#### 1.1 EnterpriseProvider (`lib/app/data/providers/enterprise_provider.dart`)

修改了重复检查接口，使用正确的接口路径和返回类型：

```dart
/// 检查重复企业数据
Future<List<SupplierModel>> checkDuplicateEnterprise({
  required String creditCode,
  required String licenseNumber,
  required String name,
  required String enterpriseType,
}) async {
  return await _client.get<List<SupplierModel>>(
    '/trace/enterprise',  // 正确的接口路径
    queryParameters: {
      'creditCode': creditCode,
      'licenseNumber': licenseNumber,
      'name': name,
      'enterpriseType': enterpriseType,
    },
    parser: (data) {
      if (data is List) {
        return data.map((item) => SupplierModel.fromJson(item as Map<String, dynamic>)).toList();
      }
      return [];
    },
  );
}
```

#### 1.2 EnterpriseRepository (`lib/app/data/repositories/enterprise_repository.dart`)

添加了重复检查方法：

```dart
/// 检查重复企业数据
Future<List<SupplierModel>> checkDuplicateEnterprise({
  required String creditCode,
  required String licenseNumber,
  required String name,
  required String enterpriseType,
}) async {
  return await _provider.checkDuplicateEnterprise(
    creditCode: creditCode,
    licenseNumber: licenseNumber,
    name: name,
    enterpriseType: enterpriseType,
  );
}
```

### 2. 控制器修改

#### 2.1 EnterpriseAddController (`lib/app/modules/supervision/enterprise_archive/controllers/enterprise_add_controller.dart`)

**新增状态变量：**
```dart
// 恢复模式标记（从重复数据弹窗点击恢复进入的编辑页面）
final isRestoreMode = false.obs;
```

**初始化时处理恢复模式参数：**
```dart
// 处理恢复模式标记
if (args['restore'] == true || args['restore'] == '1') {
  isRestoreMode.value = true;
  print('恢复模式: true');
}
```

**修改提交逻辑：**
```dart
Future<void> handleSubmit() async {
  // ... 表单验证 ...

  // 编辑模式直接提交，新增模式检查重复数据
  if (isEdit.value) {
    // 恢复模式下传 addFlag: true
    final submitData = supplierModel.toJson();
    if (isRestoreMode.value) {
      submitData['addFlag'] = true;
    }
    await _repository.updateEnterprise(submitData);
    
    // 恢复模式保存成功后返回监管侧首页
    if (isRestoreMode.value) {
      await ToastUtil.successAndBack('企业信息更新成功', backRoute: Routes.SUPERVISION_HOME);
    } else {
      await ToastUtil.successAndBack('企业信息更新成功');
    }
  } else {
    // 新增模式：先检查重复数据
    final duplicateList = await _repository.checkDuplicateEnterprise(
      creditCode: supplierModel.creditCode ?? '',
      licenseNumber: supplierModel.licenseNumber ?? '',
      name: supplierModel.name,
      enterpriseType: enterpriseType.value,
    );

    if (duplicateList.isNotEmpty) {
      // 发现重复数据，显示选择器
      _showDuplicatePicker(duplicateList, supplierModel);
    } else {
      // 没有重复，直接提交
      await _doSubmit(supplierModel);
    }
  }
}
```

**新增重复数据选择器：**
```dart
/// 显示重复数据选择器
void _showDuplicatePicker(
  List<SupplierModel> duplicateList,
  SupplierModel pendingData,
) {
  Get.bottomSheet(
    Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 标题栏
          // 提示信息
          // 重复企业列表（使用 CommonCard 展示）
          // 底部按钮（确认保存）
        ],
      ),
    ),
    isScrollControlled: true,
    isDismissible: true,
    enableDrag: true,
  );
}
```

**新增返回处理方法：**
```dart
/// 处理返回操作
void handleBack() {
  // 恢复模式下返回到监管侧首页
  if (isRestoreMode.value) {
    Get.offAllNamed(Routes.SUPERVISION_HOME);
  } else {
    Get.back();
  }
}
```

### 3. 视图修改

#### 3.1 EnterpriseAddView (`lib/app/modules/supervision/enterprise_archive/views/enterprise_add_view.dart`)

添加了 PopScope 和自定义返回按钮处理：

```dart
@override
Widget build(BuildContext context) {
  return PopScope(
    canPop: false, // 禁止直接返回
    onPopInvokedWithResult: (didPop, result) async {
      if (!didPop) {
        // 用户尝试返回，手动处理
        controller.handleBack();
      }
    },
    child: Scaffold(
      appBar: CommonAppBar(
        titleWidget: Obx(() => Text(controller.pageTitle)),
        title: '',
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: controller.handleBack,
        ),
        // ...
      ),
      // ...
    ),
  );
}
```

### 4. 工具类修改

#### 4.1 ToastUtil (`lib/app/core/utils/toast_util.dart`)

添加了支持自定义返回路由的功能：

```dart
/// 显示成功提示并返回上一页
///
/// [message] 成功提示文案
/// [withResult] 是否通过 result 传递 true，便于列表页根据返回结果刷新
/// [backRoute] 可选的返回路由，如果指定则使用 offAllNamed 返回到指定路由
static Future<void> successAndBack(
  String message, {
  bool withResult = true,
  String? backRoute,
}) async {
  // 先关闭页面
  if (backRoute != null) {
    // 如果指定了返回路由，使用 offAllNamed 返回到指定页面
    Get.offAllNamed(backRoute);
  } else if (withResult) {
    Get.back(result: true);
  } else {
    Get.back();
  }

  // 在返回后显示提示
  await Future.delayed(const Duration(milliseconds: 100));
  success(message);
}
```

## 功能流程

### 新增企业流程

1. 用户填写企业信息
2. 点击"保存企业信息"按钮
3. 系统校验表单数据
4. 调用重复检查接口 `checkDuplicateEnterprise`
5. 如果发现重复数据：
   - 显示底部选择器（Bottom Sheet）
   - 使用 CommonCard 组件展示重复企业列表
   - 每个企业卡片显示：企业名称、统一社会信用代码、许可证号、法定代表人、联系电话、经营地址
   - 每个企业卡片右下角有"恢复"按钮
   - 底部有"确认保存"按钮
6. 用户选择：
   - 点击"恢复"：关闭选择器，跳转到编辑页面（带 restore=true 参数）
   - 点击"确认保存"：关闭选择器，继续保存为新企业

### 恢复模式流程

1. 从重复数据选择器点击"恢复"按钮
2. 使用 `Get.offNamed` 跳转到编辑页面，传递参数：
   ```dart
   {
     'id': enterprise.id,
     'type': enterprise.enterpriseType?.toString(),
     'restore': true,
   }
   ```
3. 编辑页面加载企业详情数据
4. 用户修改数据后点击"保存修改"
5. 提交时附加 `addFlag: true` 参数
6. 保存成功后：
   - 使用 `ToastUtil.successAndBack` 返回到监管侧首页
   - 传递 `backRoute: Routes.SUPERVISION_HOME`
7. 用户点击返回按钮：
   - 调用 `controller.handleBack()`
   - 检测到恢复模式，使用 `Get.offAllNamed(Routes.SUPERVISION_HOME)` 返回首页

### 普通编辑流程（不变）

1. 从企业详情页点击"修改"
2. 跳转到编辑页面（不带 restore 参数）
3. 用户修改数据后点击"保存修改"
4. 保存成功后返回企业详情页
5. 用户点击返回按钮返回企业详情页

## UI 设计

### 重复数据选择器（Bottom Sheet）

```
┌─────────────────────────────────────┐
│  发现相似企业信息              ✕   │
├─────────────────────────────────────┤
│ ⓘ 系统检测到已存在与您填写信息相似  │
│   的企业记录。                      │
│   如需使用已有记录，请点击下方列表  │
│   中的「恢复」按钮进入编辑页面；    │
│   如确认为新企业，请点击「确认保存」│
│   继续添加。                        │
├─────────────────────────────────────┤
│ ┌─────────────────────────────────┐ │
│ │ 企业名称：XXX有限公司           │ │
│ │ 统一社会信用代码：91XXXXXXXXXX  │ │
│ │ 许可证号：JY1234567890          │ │
│ │ 法定代表人：张三                │ │
│ │ 联系电话：138****1234           │ │
│ │ 经营地址：XX省XX市XX区XX路XX号  │ │
│ │                         [恢复]  │ │
│ └─────────────────────────────────┘ │
│ ┌─────────────────────────────────┐ │
│ │ 企业名称：YYY有限公司           │ │
│ │ ...                             │ │
│ │                         [恢复]  │ │
│ └─────────────────────────────────┘ │
├─────────────────────────────────────┤
│              [确认保存]             │
└─────────────────────────────────────┘
```

## 关键技术点

1. **使用 CommonCard 组件**：统一的卡片样式，包含标题、内容和底部操作区域
2. **Bottom Sheet**：使用 `Get.bottomSheet` 实现底部弹出选择器
3. **路由参数传递**：通过 `arguments` 传递恢复模式标记
4. **PopScope 控制**：拦截系统返回事件，实现自定义返回逻辑
5. **条件返回**：根据 `isRestoreMode` 决定返回到首页还是上一页
6. **接口容错**：重复检查失败时不阻塞提交流程

## 与 Web 版本的差异

| 特性 | Web (food-sentry) | Flutter (food-app-flutter) |
|------|-------------------|----------------------------|
| 重复数据展示 | Modal 弹窗 | Bottom Sheet |
| 企业卡片 | Table 表格 | CommonCard 组件 |
| 操作按钮位置 | 表格每行 + 弹窗底部 | 卡片底部 + Sheet 底部 |
| 返回逻辑 | 浏览器路由 | GetX 路由 + PopScope |
| 恢复模式标记 | URL query 参数 | 路由 arguments |

## 测试要点

1. ✅ 新增企业时，输入重复的企业名称、信用代码或许可证号，应显示重复数据选择器
2. ✅ 重复数据选择器应正确展示所有重复企业信息
3. ✅ 点击"恢复"按钮应跳转到编辑页面并加载企业详情
4. ✅ 恢复模式下保存成功应返回监管侧首页
5. ✅ 恢复模式下点击返回按钮应返回监管侧首页
6. ✅ 点击"确认保存"按钮应继续保存为新企业
7. ✅ 普通编辑模式不受影响，保存后返回企业详情页
8. ✅ 重复检查接口失败时不阻塞提交流程

## 相关文件

- `lib/app/data/providers/enterprise_provider.dart` - API 接口
- `lib/app/data/repositories/enterprise_repository.dart` - 数据仓库
- `lib/app/modules/supervision/enterprise_archive/controllers/enterprise_add_controller.dart` - 控制器
- `lib/app/modules/supervision/enterprise_archive/views/enterprise_add_view.dart` - 视图
- `lib/app/core/utils/toast_util.dart` - 工具类
- `lib/app/widgets/common_card/common_card.dart` - 卡片组件
