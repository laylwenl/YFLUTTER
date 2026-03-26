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
          TextButton(
            onPressed: () => controller.handleConfirm(),
            style: TextButton.styleFrom(
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text(
              '确认',
              style: TextStyle(color: Color(0xFF3C9CFF), fontSize: 16),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppConstants.spacingMedium),
        child: Column(
          children: [
            // 搜索框 - 可配置显示
            if (controller.showSearch)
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

                // 单选模式使用自定义列表
                if (!controller.isMultiSelect) {
                  return Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(
                        AppConstants.radiusSmall,
                      ),
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        children: List.generate(
                          controller.filteredList.length,
                          (index) {
                            final item = controller.filteredList[index];
                            final isLastItem =
                                index == controller.filteredList.length - 1;

                            return Column(
                              children: [
                                Obx(() {
                                  final isSelected = controller.isSelected(
                                    item['id'],
                                  );

                                  return InkWell(
                                    onTap: () {
                                      print('Item 被点击: ${item['name']}');
                                      controller.toggleSelection(item);
                                    },
                                    child: Container(
                                      height: 48,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: AppConstants.spacingMedium,
                                      ),
                                      alignment: Alignment.centerLeft,
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              item['name'] ?? '',
                                              style: TextStyle(
                                                fontSize: 16,
                                                color: isSelected
                                                    ? const Color(0xFF3C9CFF)
                                                    : const Color(0xFF333333),
                                                fontWeight: isSelected
                                                    ? FontWeight.w600
                                                    : FontWeight.normal,
                                              ),
                                            ),
                                          ),
                                          Container(
                                            width: 20,
                                            height: 20,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              border: Border.all(
                                                color: isSelected
                                                    ? const Color(0xFF3C9CFF)
                                                    : const Color(0xFFCCCCCC),
                                                width: 2,
                                              ),
                                              color: isSelected
                                                  ? const Color(0xFF3C9CFF)
                                                  : Colors.transparent,
                                            ),
                                            child: isSelected
                                                ? const Icon(
                                                    Icons.circle,
                                                    size: 10,
                                                    color: Colors.white,
                                                  )
                                                : null,
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                }),
                                if (!isLastItem)
                                  const Divider(
                                    height: 1,
                                    color: Color(0xFFF0F0F0),
                                    indent: 0,
                                    endIndent: 0,
                                  ),
                              ],
                            );
                          },
                        ),
                      ),
                    ),
                  );
                }

                // 多选模式使用自定义列表
                return Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(
                      AppConstants.radiusSmall,
                    ),
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      children: List.generate(controller.filteredList.length, (
                        index,
                      ) {
                        final item = controller.filteredList[index];
                        final isLastItem =
                            index == controller.filteredList.length - 1;

                        return Column(
                          children: [
                            Obx(() {
                              final isSelected = controller.isSelected(
                                item['id'],
                              );

                              return InkWell(
                                onTap: () {
                                  controller.toggleSelection(item);
                                },
                                child: Container(
                                  height: 48,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppConstants.spacingMedium,
                                  ),
                                  alignment: Alignment.centerLeft,
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          item['name'] ?? '',
                                          style: TextStyle(
                                            fontSize: 16,
                                            color: isSelected
                                                ? const Color(0xFF3C9CFF)
                                                : const Color(0xFF333333),
                                            fontWeight: isSelected
                                                ? FontWeight.w600
                                                : FontWeight.normal,
                                          ),
                                        ),
                                      ),
                                      Container(
                                        width: 20,
                                        height: 20,
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(
                                            4,
                                          ),
                                          border: Border.all(
                                            color: isSelected
                                                ? const Color(0xFF3C9CFF)
                                                : const Color(0xFFCCCCCC),
                                            width: 2,
                                          ),
                                          color: isSelected
                                              ? const Color(0xFF3C9CFF)
                                              : Colors.transparent,
                                        ),
                                        child: isSelected
                                            ? const Icon(
                                                Icons.check,
                                                size: 14,
                                                color: Colors.white,
                                              )
                                            : null,
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }),
                            if (!isLastItem)
                              const Divider(
                                height: 1,
                                color: Color(0xFFF0F0F0),
                                indent: 0,
                                endIndent: 0,
                              ),
                          ],
                        );
                      }),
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
