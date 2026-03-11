# 字典值说明

本文档记录系统中使用的字典类型及其对应的值。

## 食品类别 (FOOD_CATEGORY)

| itemCode | itemName | 说明 |
|----------|----------|------|
| 01 | 粮食加工品 | |
| 02 | 食用油、油脂及其制品 | |
| 03 | 调味品 | |
| 04 | 肉制品 | 需要上传检验报告 |
| 05 | 乳制品 | |
| 06 | 饮料 | |
| 07 | 方便食品 | |
| 08 | 饼干 | |
| 09 | 罐头 | |
| 10 | 冷冻饮品 | |
| 11 | 速冻食品 | |
| 12 | 薯类和膨化食品 | |
| 13 | 糖果制品 | |
| 14 | 茶叶及相关制品 | |
| 15 | 酒类 | |
| 16 | 蔬菜制品 | |
| 17 | 水果制品 | |
| 18 | 炒货食品及坚果制品 | |
| 19 | 蛋制品 | |
| 20 | 可可及焙烤咖啡产品 | |
| 21 | 食糖 | |
| 22 | 水产制品 | |
| 23 | 淀粉及淀粉制品 | |
| 24 | 糕点 | |
| 25 | 豆制品 | |
| 26 | 蜂产品 | |
| 27 | 保健产品 | |
| 28 | 特殊医学用途配方产品 | |
| 29 | 婴幼儿配方食品 | |
| 30 | 特殊膳食食品 | |
| 31 | 其他食品 | |
| 32 | 食品添加剂 | |

## 食品来源 (FOOD_SOURCE)

| itemCode | itemName | 说明 |
|----------|----------|------|
| 1 | 自产 | 不需要选择供应商 |
| 2 | 供应商 | 需要选择供应商 |

## 是否清真 (IS_HALAL)

| itemCode | itemName | 说明 |
|----------|----------|------|
| 0 | 否 | |
| 1 | 是 | |

## 业务规则

### 食品新增/编辑

1. **肉制品规则**
   - 当类别选择"肉制品"(itemCode: 04)时
   - 必须上传检验报告
   - 检验报告编号为必填

2. **供应商规则**
   - 当食品来源选择"自产"(itemCode: 1)时
     - 供应商字段禁用
     - 供应商字段不是必填
   - 当食品来源选择"供应商"(itemCode: 2)时
     - 供应商字段启用
     - 供应商字段为必填

3. **日期规则**
   - 生产日期为必填
   - 过期日期必须大于生产日期
   - 当选择生产日期后，过期日期默认为生产日期+1天

## 使用示例

```dart
import 'package:cloud_coding_archiving/app/modules/dictionary/index.dart';

// 使用字典类型常量
final dictController = Get.find<DictionaryController>();

// 获取食品类别选项
final categoryOptions = await dictController.getDictionaryOptionsMap(
  DictionaryTypes.foodCategory,
);

// 获取食品来源选项
final sourceOptions = await dictController.getDictionaryOptionsMap(
  DictionaryTypes.foodSource,
);

// 判断是否为肉制品
bool isMeatCategory(String categoryCode) {
  return categoryCode == '04'; // 肉制品的 itemCode
}

// 判断是否为自产
bool isSelfProduced(String sourceCode) {
  return sourceCode == '1'; // 自产的 itemCode
}
```

## 数据格式

### API 返回格式

```json
{
  "code": 200,
  "message": "操作成功",
  "data": [
    {
      "id": 150,
      "typeCode": "FOOD_CATEGORY",
      "typeName": "食品类别",
      "itemCode": "01",
      "itemName": "粮食加工品",
      "sortOrder": 1,
      "description": null,
      "trashed": 0,
      "createBy": null,
      "createTime": "2025-10-21 14:19:56",
      "updateBy": null,
      "updateTime": "2025-10-21 14:19:56"
    }
  ]
}
```

### 转换后的选项格式

```dart
[
  {
    'label': '粮食加工品',
    'value': '01'
  },
  {
    'label': '食用油、油脂及其制品',
    'value': '02'
  }
]
```

## 注意事项

1. itemCode 是字符串类型，比较时需要注意类型转换
2. 字典数据会自动按 sortOrder 排序
3. 字典数据会被缓存，避免重复请求
4. 肉制品的判断可以通过 itemName 包含"肉"字来实现，更灵活
