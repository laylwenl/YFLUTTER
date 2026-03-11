# Dictionary 字典模块

## 简介

字典模块提供了统一的字典数据管理功能，包括从接口获取、缓存、格式转换等。类似于 uni 项目中的字典实现。

## 目录结构

```
dictionary/
├── controllers/
│   └── dictionary_controller.dart  # 控制器（缓存管理、状态管理）
├── models/
│   └── dictionary_model.dart       # 数据模型（DictionaryItem, DictionaryOption）
├── providers/
│   └── dictionary_provider.dart    # API 接口（getDictionaryByType）
├── utils/
│   └── dictionary_utils.dart       # 工具函数（格式转换、标签匹配）
├── index.dart                      # 统一导出
└── README.md                       # 本文件
```

## 快速开始

### 1. 导入模块

```dart
import 'package:cloud_coding_archiving/app/modules/dictionary/index.dart';
```

### 2. 注册控制器

在 `AppBinding` 中注册：

```dart
Get.put(DictionaryController(), permanent: true);
```

### 3. 使用字典

```dart
final dictController = Get.find<DictionaryController>();

// 获取字典选项（Map 格式，用于 CommonSinglePicker）
final options = await dictController.getDictionaryOptionsMap('FOOD_CATEGORY');

// 获取字典标签
final label = await dictController.getDictionaryLabel('FOOD_CATEGORY', '1');
```

## 核心功能

### DictionaryController

- `getDictionary()` - 获取原始字典数据
- `getDictionaryOptions()` - 获取选项格式数据
- `getDictionaryOptionsMap()` - 获取 Map 格式数据（用于选择器）
- `getDictionaryLabel()` - 根据 code 获取 label
- `getDictionaryLabels()` - 批量获取 label
- `clearCache()` - 清除缓存
- `preloadDictionaries()` - 预加载字典

### DictionaryUtils

- `transformToOptions()` - 转换为选项格式
- `transformOptionsToMap()` - 转换为 Map 格式
- `matchLabel()` - 匹配单个标签
- `matchMultipleLabels()` - 匹配多个标签

### DictionaryProvider

- `getDictionaryByType()` - 从 API 获取字典数据

## 数据模型

### DictionaryItem（原始数据）

```dart
{
  id: 1,
  typeCode: 'FOOD_CATEGORY',
  typeName: '食品类别',
  itemCode: '1',
  itemName: '肉制品',
  sortOrder: 1,
  ...
}
```

### DictionaryOption（选项格式）

```dart
{
  label: '肉制品',
  value: '1',
  originalItem: DictionaryItem(...)
}
```

### Map 格式（用于选择器）

```dart
{
  'label': '肉制品',
  'value': '1'
}
```

## 特性

- ✅ 自动缓存（避免重复请求）
- ✅ 支持预加载
- ✅ 支持自定义排序
- ✅ 支持自定义 value/label 字段
- ✅ 支持标签匹配
- ✅ 支持批量操作
- ✅ 统一的错误处理

## 详细文档

查看 [DICTIONARY_GUIDE.md](../../../docs/DICTIONARY_GUIDE.md) 获取完整使用指南。

## 示例

参考 `lib/app/modules/shared/food_archive/controllers/food_add_controller.dart`
