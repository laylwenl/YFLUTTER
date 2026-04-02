# YSearchBar 搜索框

搜索输入组件。

## 组件说明

YSearchBar 是 Y-Design 的搜索框组件。提供沉浸式搜索体验，支持取消按钮和实时搜索。

## 参数说明

| 参数 | 类型 | 默认值 | 是否必需 | 说明 |
| :--- | :--- | :--- | :--- | :--- |
| controller | TextEditingController? | null | 否 | 输入框控制器 |
| placeholder | String | '请输入搜索内容' | 否 | 占位符文本 |
| onChanged | ValueChanged\<String\>? | null | 否 | 输入内容改变时的回调 |
| onSubmitted | ValueChanged\<String\>? | null | 否 | 提交搜索时的回调（按回车键） |
| onCancel | VoidCallback? | null | 否 | 点击取消按钮的回调 |
| showCancel | bool | true | 否 | 是否显示取消按钮 |

## 代码示例

### 基础用法
```dart
YSearchBar(
  placeholder: '搜索商品',
  onSubmitted: (value) {
    print('搜索：$value');
  },
)
```

### 实时搜索
```dart
YSearchBar(
  placeholder: '搜索用户',
  onChanged: (value) {
    _performSearch(value);
  },
)
```

### 受控输入
```dart
final TextEditingController _controller = TextEditingController();

YSearchBar(
  controller: _controller,
  placeholder: '搜索内容',
  onSubmitted: (value) {
    _search(value);
  },
  onCancel: () {
    _controller.clear();
    Navigator.pop(context);
  },
)
```

## 使用场景

- 搜索页面
- 列表筛选
- 商品搜索
- 用户搜索

## 注意事项

- 搜索框高度固定为 36px
- 取消按钮默认会调用 Navigator.pop 返回上一页
- 搜索图标固定显示在左侧
- 支持深色模式自动适配
