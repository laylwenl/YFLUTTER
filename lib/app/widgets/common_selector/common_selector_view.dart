import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:bruno/bruno.dart';
import '../../core/constants/app_constants.dart';
import '../index.dart';
import 'common_selector_controller.dart';

class CommonSelectorView extends GetView<CommonSelectorController> {
  const CommonSelectorView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBar(
        title: controller.title,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppConstants.spacingMedium),
            child: TextButton(
              onPressed: controller.handleConfirm,
              child: const Text(
                '确认',
                style: TextStyle(color: Color(0xFF3C9CFF), fontSize: 16),
              ),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppConstants.spacingMedium),
        child: Column(
          children: [
            // 搜索框
            Padding(
              padding: const EdgeInsets.only(
                bottom: AppConstants.spacingMedium,
              ),
              child: CommonSearchBar(
                hintText: '请输入名称搜索',
                backgroundColor: Colors.white,
                actionBackgroundColor: const Color(0xFF3C9CFF),
                actionTextColor: Colors.white,
                iconColor: const Color(0xFF999999),
                textColor: const Color(0xFF333333),
                hintTextColor: const Color(0xFF999999),
                onSearch: controller.onSearchChanged,
              ),
            ),
            // 列表 - 使用 Bruno 组件
            Expanded(
              child: Obx(() {
                if (controller.loading.value) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (controller.filteredList.isEmpty) {
                  return const Center(
                    child: Text(
                      '暂无数据',
                      style: TextStyle(color: Color(0xFF999999), fontSize: 14),
                    ),
                  );
                }

                // 单选模式使用 Bruno 的纵向单选组件
                if (!controller.isMultiSelect) {
                  return Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(
                        AppConstants.radiusSmall,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(
                        AppConstants.radiusSmall,
                      ),
                      child: BrnPortraitRadioGroup.withOptions(
                        isEdit: true,
                        selectedOption: controller.tempSelectedIds.isNotEmpty
                            ? BrnPortraitRadioGroupOption(
                                title:
                                    controller.filteredList.firstWhereOrNull(
                                      (item) =>
                                          item['id'] ==
                                          controller.tempSelectedIds.first,
                                    )?['name'] ??
                                    '',
                              )
                            : null,
                        options: controller.filteredList
                            .map(
                              (item) => BrnPortraitRadioGroupOption(
                                title: item['name'] ?? '',
                              ),
                            )
                            .toList(),
                        onChanged: (old, newOption) {
                          // 找到选中的项
                          final selectedItem = controller.filteredList
                              .firstWhereOrNull(
                                (item) => item['name'] == newOption.title,
                              );
                          if (selectedItem != null) {
                            controller.toggleSelection(selectedItem);
                          }
                        },
                      ),
                    ),
                  );
                }

                // 多选模式使用 Bruno 的纵向多选组件
                return Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(
                      AppConstants.radiusSmall,
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(
                      AppConstants.radiusSmall,
                    ),
                    child: BrnMultiChoicePortraitInputFormItem(
                      title: '',
                      isEdit: true,
                      value: controller.tempSelectedIds
                          .map(
                            (id) =>
                                controller.filteredList
                                    .firstWhereOrNull(
                                      (item) => item['id'] == id,
                                    )?['name']
                                    ?.toString() ??
                                '',
                          )
                          .where((name) => name.isNotEmpty)
                          .toList()
                          .cast<String>(),
                      options: controller.filteredList
                          .map((item) => item['name']?.toString() ?? '')
                          .toList()
                          .cast<String>(),
                      onChanged: (oldValue, newValue) {
                        // 找到所有选中的项
                        final selectedItems = controller.filteredList
                            .where((item) => newValue.contains(item['name']))
                            .toList();

                        // 更新选中状态
                        controller.tempSelectedIds.clear();
                        for (var item in selectedItems) {
                          controller.tempSelectedIds.add(item['id']);
                        }
                      },
                    ),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
