# YSwitch 开关

开关选择器组件。

## 组件说明

YSwitch 是 Y-Design 的开关组件。用于在两个互斥状态间切换，常用于设置项的开启/关闭。

## 参数说明

| 参数 | 类型 | 默认值 | 是否必需 | 说明 |
| :--- | :--- | :--- | :--- | :--- |
| value | bool | - | 是 | 开关状态 |
| onChanged | ValueChanged\<bool\>? | null | 否 | 状态改变回调 |
| isDisabled | bool | false | 否 | 是否禁用 |

## 代码示例

### 基础用法
```dart
bool isEnabled = false;

YSwitch(
  value: isEnabled,
  onChanged: (value) {
    setState(() => isEnabled = value);
  },
)
```

### 带标签
```dart
Row(
  mainAxisAlignment: MainAxisAlignment.spaceBetween,
  children: [
    Text('推送通知'),
    YSwitch(
      value: notificationEnabled,
      onChanged: (value) {
        setState(() => notificationEnabled = value);
      },
    ),
  ],
)
```

### 禁用状态
```dart
YSwitch(
  value: true,
  isDisabled: true,
)
```

### 设置页面示例
```dart
class SettingsPage extends StatefulWidget {
  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool pushEnabled = true;
  bool soundEnabled = false;
  bool vibrationEnabled = true;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
          title: Text('推送通知'),
          trailing: YSwitch(
            value: pushEnabled,
            onChanged: (value) {
              setState(() => pushEnabled = value);
            },
          ),
        ),
        ListTile(
          title: Text('声音提醒'),
          trailing: YSwitch(
            value: soundEnabled,
            onChanged: (value) {
              setState(() => soundEnabled = value);
            },
          ),
        ),
        ListTile(
          title: Text('震动反馈'),
          trailing: YSwitch(
            value: vibrationEnabled,
            onChanged: (value) {
              setState(() => vibrationEnabled = value);
            },
          ),
        ),
      ],
    );
  }
}
```

## 使用场景

- 设置项开关
- 功能启用/禁用
- 权限控制
- 状态切换

## 注意事项

- 开启状态显示主题色
- 关闭状态显示灰色
- 禁用状态下不可点击
- 支持深色模式自动适配
