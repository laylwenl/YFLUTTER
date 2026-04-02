import 'package:flutter/material.dart';
import 'package:y_flutter/app/widgets/y_cascader/y_cascader.dart';

import 'shared_showcase.dart';

class YCascaderShowcase extends StatelessWidget {
  const YCascaderShowcase({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ShowcaseSection(
          title: '基础用法',
          demo: YCascader(
            options: const [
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
                      YCascaderOption(label: '江北区', value: 'jiangbei'),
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
                      YCascaderOption(label: '秦淮区', value: 'qinhuai'),
                    ],
                  ),
                ],
              ),
            ],
            onChanged: (values) {
              // 选中值改变
            },
          ),
          codeSnippet: '''
// 基础级联选择：用于多层级关联数据的展示与选择
YCascader(
  options: [
    YCascaderOption(
      label: '浙江', // 节点显示名称
      value: 'zj',   // 节点唯一标识
      children: [    // 子级节点列表
        YCascaderOption(label: '杭州', value: 'hz'),
        YCascaderOption(label: '宁波', value: 'nb'),
      ],
    ),
    YCascaderOption(label: '上海', value: 'sh'),
  ],
  onConfirm: (vals) {
    // vals 为所选层级的路径值列表，例如 ['zj', 'hz']
    print('已确认选择路径: \$vals');
  },
),
''',
          params: const {
            'options': 'List<YCascaderOption> - 级联选项数据',
            'value': 'List<String>? - 当前选中值',
            'onChanged': 'ValueChanged<List<String>>? - 选中值改变回调',
            'placeholder': 'String - 占位文本，默认"请选择"',
          },
        ),
      ],
    );
  }
}
