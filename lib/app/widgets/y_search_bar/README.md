# CommonSearchBar 通用搜索框组件

## 功能说明

通用搜索框组件，完全按照 uni 项目 SearchBar 样式实现，支持自定义颜色、圆角等样式。

## 使用方法

### 基础用法

```dart
import 'package:your_app/app/widgets/common_search_bar/common_search_bar.dart';

CommonSearchBar(
  hintText: '请输入搜索内容',
  onSearch: (keyword) {
    print('搜索: $keyword');
  },
)
```

### 自定义样式

```dart
CommonSearchBar(
  hintText: '请输入通知公告名称',
  backgroundColor: Colors.white,
  actionBackgroundColor: Color(0xFF3C9CFF),
  actionTextColor: Colors.white,
  iconColor: Color(0xFF999999),
  textColor: Color(0xFF333333),
  hintTextColor: Color(0xFF999999),
  borderRadius: 12,
  onSearch: (keyword) {
    // 处理搜索逻辑
  },
  onClear: () {
    // 处理清除逻辑
  },
)
```

## 参数说明

| 参数 | 类型 | 必填 | 默认值 | 说明 |
|------|------|------|--------|------|
| hintText | String | 是 | - | 提示文本 |
| onSearch | Function(String) | 是 | - | 搜索回调，参数为搜索关键词 |
| onClear | VoidCallback? | 否 | null | 清除回调 |
| backgroundColor | Color | 否 | Color(0xFF0E1A60) | 搜索框背景色 |
| actionBackgroundColor | Color | 否 | Color(0xFF0E1A60) | 搜索按钮背景色 |
| actionTextColor | Color | 否 | Colors.white | 搜索按钮文本颜色 |
| borderRadius | double | 否 | 24 | 圆角半径 |
| height | double | 否 | 40 | 高度 |
| padding | EdgeInsets | 否 | EdgeInsets.zero | 外边距 |
| iconColor | Color | 否 | Colors.white | 图标颜色 |
| textColor | Color | 否 | Colors.white | 文本颜色 |
| hintTextColor | Color | 否 | Colors.white | 提示文本颜色 |

## 功能特性

- ✅ 支持输入搜索关键词
- ✅ 支持点击搜索按钮触发搜索
- ✅ 支持回车键触发搜索
- ✅ 支持清除按钮（输入内容时显示）
- ✅ 完全自定义样式
- ✅ 响应式UI更新

## 示例

```dart
class ExamplePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: EdgeInsets.all(12),
        child: CommonSearchBar(
          hintText: '请输入搜索内容',
          backgroundColor: Colors.white,
          actionBackgroundColor: Color(0xFF3C9CFF),
          actionTextColor: Colors.white,
          iconColor: Color(0xFF999999),
          textColor: Color(0xFF333333),
          hintTextColor: Color(0xFF999999),
          onSearch: (keyword) {
            print('搜索关键词: $keyword');
          },
        ),
      ),
    );
  }
}
```
