# YDialog 对话框

模态对话框组件。

## 组件说明

YDialog 是 Y-Design 的对话框组件。支持标题、内容、取消/确定操作，用于需要用户确认或输入的场景。

## 静态方法

### YDialog.show - 显示对话框

**参数说明：**

| 参数 | 类型 | 默认值 | 是否必需 | 说明 |
| :--- | :--- | :--- | :--- | :--- |
| context | BuildContext | - | 是 | 上下文 |
| title | String | - | 是 | 对话框标题 |
| content | String? | null | 否 | 对话框内容 |
| confirmText | String | '确定' | 否 | 确定按钮文字 |
| cancelText | String | '取消' | 否 | 取消按钮文字 |
| onConfirm | VoidCallback? | null | 否 | 确定按钮回调 |
| onCancel | VoidCallback? | null | 否 | 取消按钮回调 |
| showCancel | bool | true | 否 | 是否显示取消按钮 |

## 代码示例

### 基础用法
```dart
YDialog.show(
  context,
  title: '提示',
  content: '确定要删除吗？',
  onConfirm: () {
    print('确认删除');
  },
)
```

### 只有确定按钮
```dart
YDialog.show(
  context,
  title: '通知',
  content: '操作成功',
  showCancel: false,
)
```

### 自定义按钮文字
```dart
YDialog.show(
  context,
  title: '退出登录',
  content: '确定要退出当前账号吗？',
  confirmText: '退出',
  cancelText: '再想想',
  onConfirm: () {
    // 执行退出逻辑
  },
)
```

### 异步操作
```dart
Future<void> deleteItem() async {
  YDialog.show(
    context,
    title: '删除确认',
    content: '删除后无法恢复，确定要删除吗？',
    onConfirm: () async {
      Navigator.pop(context);
      YLoading.show(context, text: '删除中...');
      await api.delete();
      Navigator.pop(context);
      YToast.success(context, '删除成功');
    },
  );
}
```

## 使用场景

- 删除确认
- 退出登录
- 重要操作确认
- 简单信息提示

## 注意事项

- 对话框会阻止用户操作背景内容
- 点击遮罩层不会关闭对话框
- 未设置回调时，按钮默认行为是关闭对话框
- 支持深色模式自动适配

---

# YActionSheet 动作面板

底部弹出的动作选择面板。

## 组件说明

YActionSheet 是 Y-Design 的动作面板组件。从底部弹出，展示多个操作选项供用户选择。

## 静态方法

### YActionSheet.show - 显示动作面板

**参数说明：**

| 参数 | 类型 | 默认值 | 是否必需 | 说明 |
| :--- | :--- | :--- | :--- | :--- |
| context | BuildContext | - | 是 | 上下文 |
| actions | List\<YActionItem\> | - | 是 | 动作项列表 |
| title | String? | null | 否 | 面板标题 |
| cancelText | String | '取消' | 否 | 取消按钮文字 |

## YActionItem 参数

| 参数 | 类型 | 默认值 | 是否必需 | 说明 |
| :--- | :--- | :--- | :--- | :--- |
| label | String | - | 是 | 动作文字 |
| onTap | VoidCallback? | null | 否 | 点击回调 |
| isDanger | bool | false | 否 | 是否为危险操作（显示红色） |
| isBold | bool | false | 否 | 是否加粗显示 |

## 代码示例

### 基础用法
```dart
YActionSheet.show(
  context,
  actions: [
    YActionItem(
      label: '拍照',
      onTap: () => print('拍照'),
    ),
    YActionItem(
      label: '从相册选择',
      onTap: () => print('选择相册'),
    ),
  ],
)
```

### 带标题
```dart
YActionSheet.show(
  context,
  title: '选择操作',
  actions: [
    YActionItem(label: '编辑', onTap: () {}),
    YActionItem(label: '分享', onTap: () {}),
  ],
)
```

### 危险操作
```dart
YActionSheet.show(
  context,
  actions: [
    YActionItem(label: '编辑', onTap: () {}),
    YActionItem(
      label: '删除',
      isDanger: true,
      onTap: () {
        // 删除操作
      },
    ),
  ],
)
```

### 加粗选项
```dart
YActionSheet.show(
  context,
  actions: [
    YActionItem(
      label: '推荐操作',
      isBold: true,
      onTap: () {},
    ),
    YActionItem(label: '其他操作', onTap: () {}),
  ],
)
```

## 使用场景

- 图片选择（拍照/相册）
- 分享操作
- 更多操作选项
- 删除确认

## 注意事项

- 点击任意选项或取消按钮会自动关闭面板
- 点击遮罩层也会关闭面板
- 危险操作会以红色显示
- 取消按钮固定在底部，与选项区域有间隔
- 支持深色模式自动适配
