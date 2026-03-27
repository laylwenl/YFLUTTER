# TreeSelector 树形选择器

基于 `flutter_fancy_tree_view` 封装的树形选择器组件，支持单选、多选、级联选择和搜索功能。

## 功能特性

- ✅ 单选/多选模式
- ✅ 级联选择（选中父级自动选中所有子级）
- ✅ 半选状态显示（部分子级选中时显示减号）
- ✅ 搜索功能（可配置）
- ✅ 展开/折叠节点
- ✅ 搜索时自动展开匹配节点
- ✅ 与 Common_selector 一致的 API 风格

## 使用方法

### 基本用法

```dart
await Get.toNamed(
  Routes.TREE_SELECTOR,
  arguments: {
    'title': '选择组织机构',
    'isMultiSelect': true,        // 是否多选，默认 false
    'showSearch': true,            // 是否显示搜索框，默认 true
    'cascadeSelect': false,        // 是否级联选择，默认 false
    'expandAll': true,             // 是否默认展开所有节点，默认 true
    'treeData': treeData,          // 树形数据
    'selectedIds': [1, 2, 3],      // 已选中的 ID 列表
    'onConfirm': (List<Map<String, dynamic>> selected) {
      // 确认选择的回调
      print('选中的节点: $selected');
    },
  },
);
```

### 数据格式

树形数据格式：

```dart
final treeData = [
  {
    'id': 1,
    'name': '浙江省',
    'children': [
      {
        'id': 2,
        'name': '杭州市',
        'children': [
          {'id': 3, 'name': '西湖区', 'children': []},
          {'id': 4, 'name': '滨江区', 'children': []},
        ],
      },
      {
        'id': 5,
        'name': '宁波市',
        'children': [],
      },
    ],
  },
];
```

### 参数说明

| 参数 | 类型 | 必填 | 默认值 | 说明 |
|------|------|------|--------|------|
| title | String | 否 | '选择' | 标题 |
| isMultiSelect | bool | 否 | false | 是否多选 |
| showSearch | bool | 否 | true | 是否显示搜索框 |
| cascadeSelect | bool | 否 | false | 是否级联选择（选中父级时自动选中所有子级） |
| expandAll | bool | 否 | true | 是否默认展开所有节点 |
| treeData | List<Map> | 是 | - | 树形数据 |
| selectedIds | List | 否 | [] | 已选中的 ID 列表 |
| onConfirm | Function | 是 | - | 确认选择的回调 |
| onLoadData | Function | 否 | null | 动态加载数据的回调 |

### 级联选择示例

启用级联选择后，选中父节点会自动选中所有子节点，取消选中父节点会自动取消所有子节点：

```dart
await Get.toNamed(
  Routes.TREE_SELECTOR,
  arguments: {
    'title': '选择部门',
    'isMultiSelect': true,
    'cascadeSelect': true,  // 启用级联选择
    'treeData': departmentTree,
    'onConfirm': (selected) {
      print('选中的部门: $selected');
    },
  },
);
```

### 动态加载数据

```dart
await Get.toNamed(
  Routes.TREE_SELECTOR,
  arguments: {
    'title': '选择组织',
    'onLoadData': () async {
      // 异步加载数据
      final data = await organizationRepository.getTree();
      return data.map((e) => e.toMap()).toList();
    },
    'onConfirm': (selected) {
      print('选中: $selected');
    },
  },
);
```

## 选中状态说明

### 单选模式
- 圆形单选框
- 只能选中一个节点

### 多选模式（不启用级联）
- 方形复选框
- 可以选中多个节点
- 节点之间互不影响

### 多选模式（启用级联）
- 方形复选框
- 选中父节点自动选中所有子节点
- 取消父节点自动取消所有子节点
- 支持半选状态显示：
  - ✓ 全选：所有子节点都选中
  - - 半选：部分子节点选中
  - ☐ 未选：没有子节点选中

## 注意事项

1. 树形数据必须包含 `id`、`name`、`children` 字段
2. `id` 可以是任意类型（int、String 等），但必须唯一
3. 级联选择只在多选模式下生效
4. 搜索功能会自动展开匹配的节点及其父节点
5. 默认展开所有节点（`expandAll: true`），如果树层级很深或节点很多，建议设置为 `false` 以提升性能
