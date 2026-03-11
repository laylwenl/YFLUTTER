# SectionTitle 区块标题组件

## 功能说明

带下划线装饰的区块标题组件，支持自定义样式和右侧插槽。

## 使用方法

### 基础用法

```dart
import 'package:your_app/app/widgets/section_title/section_title.dart';

SectionTitle(title: '企业管理')
```

### 带右侧插槽

```dart
SectionTitle(
  title: '培训课程',
  trailing: GestureDetector(
    onTap: () {
      print('查看更多');
    },
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '查看更多',
          style: TextStyle(
            fontSize: 14,
            color: Color(0xFF3C9CFF),
          ),
        ),
        Icon(
          Icons.chevron_right,
          size: 18,
          color: Color(0xFF3C9CFF),
        ),
      ],
    ),
  ),
)
```

### 自定义样式

```dart
SectionTitle(
  title: '我的标题',
  fontSize: 18,
  textColor: Color(0xFF333333),
  underlineWidth: 50,
  underlineHeight: 3,
  marginBottom: 20,
  gradientStartColor: Color(0xFF3C9CFF),
  gradientEndColor: Color(0xFF80BDFF),
)
```

## 参数说明

| 参数 | 类型 | 必填 | 默认值 | 说明 |
|------|------|------|--------|------|
| title | String | 是 | - | 标题文本 |
| fontSize | double? | 否 | 16 | 字体大小 |
| textColor | Color? | 否 | Color(0xFF323233) | 文本颜色 |
| underlineWidth | double? | 否 | 40 | 下划线宽度 |
| underlineHeight | double? | 否 | 4 | 下划线高度 |
| marginBottom | double? | 否 | 16 | 底部外边距 |
| alignment | Alignment? | 否 | null | 对齐方式 |
| gradientStartColor | Color? | 否 | Color(0xFF004DF3) | 渐变起始颜色 |
| gradientEndColor | Color? | 否 | Color(0xFFD2DAEB) | 渐变结束颜色 |
| trailing | Widget? | 否 | null | 右侧插槽内容 |

## 功能特性

- ✅ 带渐变色下划线装饰
- ✅ 支持自定义字体大小和颜色
- ✅ 支持自定义下划线样式
- ✅ 支持右侧插槽（如"查看更多"按钮）
- ✅ 灵活的样式配置

## 示例

```dart
class ExamplePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // 基础标题
        SectionTitle(title: '基础标题'),
        
        // 带查看更多
        SectionTitle(
          title: '培训课程',
          trailing: GestureDetector(
            onTap: () {},
            child: Text(
              '查看更多',
              style: TextStyle(color: Color(0xFF3C9CFF)),
            ),
          ),
        ),
        
        // 自定义样式
        SectionTitle(
          title: '自定义标题',
          fontSize: 18,
          underlineWidth: 60,
          gradientStartColor: Color(0xFFFF6B6B),
          gradientEndColor: Color(0xFFFFB6B6),
        ),
      ],
    );
  }
}
```
