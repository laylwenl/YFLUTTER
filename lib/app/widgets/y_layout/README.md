# YLayout 栅格与布局系统

## 功能说明

`YLayout` 是一套基于 24 栅格设计的布局系统，旨在为复杂页面提供灵活、响应式的结构支撑。配合 `YAffix` 组件，可实现元素的吸顶或固定定位。

---

## 1. YGrid (YRow & YCol)

24 栅格化布局方案，支持自定义间距与偏移。

### YRow 参数说明

| 参数 | 类型 | 默认值 | 说明 |
| :--- | :--- | :--- | :--- |
| children | List<YCol> | - | 栅格列列表 |
| gutter | double | 0 | 栅格间的像素间距 |

### YCol 参数说明

| 参数 | 类型 | 默认值 | 说明 |
| :--- | :--- | :--- | :--- |
| span | int | 24 | 占位格数 (共 24 格) |
| offset | int | 0 | 偏移格数 |
| child | Widget? | - | 内容组件 |

### 代码示例

```dart
import 'package:y_flutter/app/widgets/y_grid/y_grid.dart';

// 两列等宽布局，间距 16
YRow(
  gutter: 16,
  children: [
    YCol(span: 12, child: Container(color: Colors.blue, height: 50)),
    YCol(span: 12, child: Container(color: Colors.red, height: 50)),
  ],
)
```

---

## 2. YAffix 固钉

将内容固定在屏幕指定位置，常用于侧边栏或特定操作按钮的吸顶效果。

### 参数说明

| 参数 | 类型 | 默认值 | 说明 |
| :--- | :--- | :--- | :--- |
| child | Widget | - | 需要固定的源组件 |
| offsetTop | double | 0 | 距离屏幕顶部的偏移量 |

### 代码示例

```dart
import 'package:y_flutter/app/widgets/y_layout/y_affix.dart';

YAffix(
  offsetTop: 100,
  child: YButton(text: '固定在屏顶 100px 处'),
)
```

---

## 注意事项

1. **栅格总量**：`YCol` 的 `span` 总和建议控制在 24 以内以保证布局整齐。
2. **响应式建议**：结合 `LayoutBuilder` 可根据屏幕宽度动态调整 `span` 值。
3. **相关组件**：
   - 更多卡片化布局，请参考 [YCard](../y_card/README.md)。
   - 更多单元格展示，请参考 [YCell](../y_cell/README.md)。
   - 更多间距控制，请参考 [YSpace](../y_space/README.md)。
