# YCascader 级联选择

级联选择组件，用于多级分类选择。

## 组件说明

YCascader 是 Y-Design 的级联选择组件。用于从一组相关联的数据集合中进行选择，例如省市区三级联动。

## 参数说明

| 参数 | 类型 | 默认值 | 是否必需 | 说明 |
| :--- | :--- | :--- | :--- | :--- |
| options | List\<YCascaderOption\> | - | 是 | 选项数据 |
| value | List\<String\>? | null | 否 | 当前选中的值 |
| onChanged | ValueChanged\<List\<String\>\>? | null | 否 | 选中值改变回调 |
| placeholder | String | '请选择' | 否 | 占位符文本 |

## YCascaderOption 参数

| 参数 | 类型 | 默认值 | 是否必需 | 说明 |
| :--- | :--- | :--- | :--- | :--- |
| label | String | - | 是 | 显示文本 |
| value | String | - | 是 | 选项值 |
| children | List\<YCascaderOption\>? | null | 否 | 子选项 |

## 代码示例

### 基础用法
```dart
List<String>? selectedArea;

YCascader(
  options: [
    YCascaderOption(
      label: '浙江省',
      value: 'zhejiang',
      children: [
        YCascaderOption(
          label: '杭州市',
          value: 'hangzhou',
          children: [
            YCascaderOption(label: '西湖区', value: 'xihu'),
            YCascaderOption(label: '滨江区', value: 'binjiang'),
          ],
        ),
        YCascaderOption(
          label: '宁波市',
          value: 'ningbo',
          children: [
            YCascaderOption(label: '海曙区', value: 'haishu'),
          ],
        ),
      ],
    ),
    YCascaderOption(
      label: '江苏省',
      value: 'jiangsu',
      children: [
        YCascaderOption(
          label: '南京市',
          value: 'nanjing',
          children: [
            YCascaderOption(label: '玄武区', value: 'xuanwu'),
          ],
        ),
      ],
    ),
  ],
  value: selectedArea,
  onChanged: (values) {
    setState(() => selectedArea = values);
  },
)
```

### 自定义占位符
```dart
YCascader(
  options: areaOptions,
  placeholder: '请选择地区',
  onChanged: (values) {},
)
```

## 使用场景

- 省市区选择
- 分类选择
- 组织架构选择
- 多级菜单选择

## 注意事项

- 最多支持 3 级联动
- 选中值为数组，按层级顺序排列
- 点击确定按钮后才会触发 onChanged
- 支持深色模式自动适配
