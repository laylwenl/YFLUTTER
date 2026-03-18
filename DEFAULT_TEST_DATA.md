# 企业新增默认测试数据

## 功能说明

为了方便测试企业新增和重复校验功能，在新增模式下自动填充默认测试数据。

## 默认数据

### 基本信息
- **企业全称**: ceshi
- **统一社会信用代码**: 123456789012345678
- **法定代表人**: 测试法人
- **联系电话**: 13800138000
- **登记机关名称**: 测试登记机关
- **许可证号**: 123
- **注册资本**: 100 万元
- **经营地址**: 测试经营地址
- **经营范围**: 测试经营范围

### 日期字段
- **成立日期**: 当前日期 - 5 年
- **许可有效期**: 当前日期 + 5 年

### 选择字段
- **登记状态**: 第一个选项（通常是"在营"）
- **风险等级**: 第一个选项（通常是"A"）
- **是否清真**: "否"（如果存在该选项）

### 企业类型特定字段

#### 生产企业（type=1）
- **食品类别**: 第一个选项
- **主体类型**: 第一个选项

#### 流通企业（type=2）
- **经营项目**: 第一个选项
- **主体类型**: 第一个选项

#### 餐饮企业（type=3）
- **主体业态**: 第一个选项
- **主体类型**: 第一个选项

## 实现逻辑

### 触发条件
默认数据仅在以下情况下自动填充：
1. 新增模式（非编辑模式）
2. 非恢复模式（不是从重复数据恢复）

### 实现代码

```dart
/// 设置默认测试数据
void _setDefaultTestData() {
  // 延迟设置，确保字典数据已加载
  Future.delayed(const Duration(milliseconds: 500), () {
    // 基本信息
    nameController.text = 'ceshi';
    creditCodeController.text = '123456789012345678';
    legalPersonNameController.text = '测试法人';
    contactNumberController.text = '13800138000';
    registrationAuthorityController.text = '测试登记机关';
    licenseNumberController.text = '123';
    registeredCapitalController.text = '100';
    businessAddressController.text = '测试经营地址';
    businessScopeController.text = '测试经营范围';

    // 日期字段
    final now = DateTime.now();
    form['establishedAt'] = CommonDatePicker.formatDate(
      DateTime(now.year - 5, now.month, now.day),
    );
    form['licenseExpireDate'] = CommonDatePicker.formatDate(
      DateTime(now.year + 5, now.month, now.day),
    );

    // 选择字段 - 使用第一个选项作为默认值
    if (registerStatusOptions.isNotEmpty) {
      form['registerStatus'] = registerStatusOptions[0]['value'];
    }

    if (riskLevelOptions.isNotEmpty) {
      form['riskLevel'] = riskLevelOptions[0]['value'];
    }

    if (isHalalOptions.isNotEmpty) {
      final noOption = isHalalOptions.firstWhereOrNull(
        (opt) => opt['label'] == '否' || opt['value'] == '0',
      );
      form['isHalal'] = noOption?['value'] ?? isHalalOptions[0]['value'];
    }

    if (subjectTypeOptions.isNotEmpty) {
      form['subjectType'] = subjectTypeOptions[0]['value'];
    }

    // 根据企业类型设置特定字段
    if (enterpriseType.value == '1') {
      // 生产企业：设置食品类别
      if (foodCategoryOptions.isNotEmpty) {
        form['foodCategory'] = foodCategoryOptions[0]['value'];
      }
    } else if (enterpriseType.value == '2') {
      // 流通企业：设置经营项目
      if (circulationBusinessItemsOptions.isNotEmpty) {
        form['businessItems'] = circulationBusinessItemsOptions[0]['value'];
      }
    } else if (enterpriseType.value == '3') {
      // 餐饮企业：设置主体业态
      if (cateringBusinessFormatOptions.isNotEmpty) {
        form['businessFormat'] = cateringBusinessFormatOptions[0]['value'];
      }
    }

    print('已设置默认测试数据');
  });
}
```

### 调用时机

在 `onInit` 方法中，根据路由参数判断：

```dart
if (args is Map<String, dynamic>) {
  // 处理企业类型参数
  if (args['type'] != null) {
    enterpriseType.value = args['type'].toString();
  }

  // 处理恢复模式标记
  if (args['restore'] == true || args['restore'] == '1') {
    isRestoreMode.value = true;
  }

  // 处理编辑信息
  if (args['id'] != null) {
    isEdit.value = true;
    enterpriseId = args['id'] as int;
    _loadEnterpriseDetail(enterpriseId!);
  } else {
    // 新增模式：设置默认测试数据
    _setDefaultTestData();
  }
} else if (args is int) {
  // 编辑模式
  isEdit.value = true;
  enterpriseId = args;
  _loadEnterpriseDetail(enterpriseId!);
} else {
  // 没有参数：新增模式，设置默认测试数据
  _setDefaultTestData();
}
```

## 延迟设置的原因

使用 `Future.delayed(const Duration(milliseconds: 500))` 延迟 500ms 设置数据，原因：
1. 确保字典数据已从服务器加载完成
2. 确保所有 TextEditingController 的 listener 已注册
3. 避免在初始化过程中触发不必要的校验

## 测试重复校验功能

使用默认数据可以快速测试重复校验功能：

1. 打开企业新增页面（自动填充默认数据）
2. 点击"保存企业信息"按钮
3. 第一次保存会成功创建企业
4. 再次打开企业新增页面（再次填充相同的默认数据）
5. 点击"保存企业信息"按钮
6. 应该触发重复校验，显示底部选择器
7. 可以测试"恢复"和"确认保存"功能

## 如何禁用默认数据

如果不需要默认数据，有两种方式：

### 方式 1: 注释掉调用
在 `onInit` 方法中注释掉 `_setDefaultTestData()` 的调用：

```dart
} else {
  // 新增模式：设置默认测试数据
  // _setDefaultTestData(); // 注释掉这行
}
```

### 方式 2: 添加环境变量控制
在 `_setDefaultTestData` 方法开头添加判断：

```dart
void _setDefaultTestData() {
  // 仅在开发环境启用默认数据
  if (!kDebugMode) return;
  
  // 延迟设置，确保字典数据已加载
  Future.delayed(const Duration(milliseconds: 500), () {
    // ...
  });
}
```

## 注意事项

1. **生产环境**: 建议在生产环境中禁用默认数据功能
2. **数据冲突**: 如果数据库中已存在相同的测试数据，会触发重复校验
3. **字典依赖**: 默认数据依赖字典数据，如果字典加载失败，部分字段可能为空
4. **企业类型**: 不同企业类型的必填字段不同，默认数据会根据企业类型自动调整

## 相关文件

- `lib/app/modules/supervision/enterprise_archive/controllers/enterprise_add_controller.dart`
  - `_setDefaultTestData()` 方法：设置默认测试数据
  - `onInit()` 方法：判断是否需要设置默认数据
