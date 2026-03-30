import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../data/models/food_model.dart';
import '../../../../data/repositories/food_repository.dart';
import '../../../../widgets/index.dart';
import '../../../../core/utils/toast_util.dart';

class EnterpriseFoodTab extends StatefulWidget {

  const EnterpriseFoodTab({required this.enterpriseId, super.key});
  final int enterpriseId;

  @override
  State<EnterpriseFoodTab> createState() => _EnterpriseFoodTabState();
}

class _EnterpriseFoodTabState extends State<EnterpriseFoodTab> {
  final FoodRepository _repository = FoodRepository();
  final foodList = <FoodModel>[].obs;
  final isLoading = false.obs;
  final isLoadingMore = false.obs;
  final hasMore = true.obs;

  int _pageNum = 1;
  final int _pageSize = 10;

  @override
  void initState() {
    super.initState();
    _fetchFoodList();
  }

  Future<void> _fetchFoodList({bool isRefresh = false}) async {
    if (isRefresh) {
      _pageNum = 1;
      hasMore.value = true;
    }

    if (!hasMore.value && !isRefresh) {
      return;
    }

    if (_pageNum == 1) {
      isLoading.value = true;
    } else {
      isLoadingMore.value = true;
    }

    try {
      final result = await _repository.getFoodList(
        pageNum: _pageNum,
        pageSize: _pageSize,
        enterpriseId: widget.enterpriseId,
      );

      if (isRefresh) {
        foodList.value = result.list;
      } else {
        foodList.addAll(result.list);
      }

      final loadedCount = foodList.length;
      hasMore.value = loadedCount < result.total;

      if (hasMore.value) {
        _pageNum++;
      }
    } on ApiException catch (e) {
      ToastUtil.error(e.message);
    } catch (e) {
      ToastUtil.error('获取食品列表失败');
    } finally {
      isLoading.value = false;
      isLoadingMore.value = false;
    }
  }

  void _loadMore() {
    if (hasMore.value && !isLoadingMore.value) {
      _fetchFoodList();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return Padding(
        padding: const EdgeInsets.only(top: AppConstants.spacingMedium),
        child: CommonListView(
          itemCount: foodList.length,
          isLoading: isLoading.value,
          isLoadingMore: isLoadingMore.value,
          hasMore: hasMore.value,
          isEmpty: foodList.isEmpty,
          emptyText: '暂无食品信息',
          onRefresh: () => _fetchFoodList(isRefresh: true),
          onLoadMore: _loadMore,
          itemBuilder: (context, index) {
            final food = foodList[index];
            return CommonCard(
              title: food.foodName,
              onTap: () {
                Get.toNamed(
                  '/shared/food-detail',
                  arguments: {
                    'foodId': food.id,
                    'readOnly': true, // 只读模式，不显示修改删除按钮
                  },
                );
              },
              content: Column(
                children: [
                  _buildInfoItem('厂家', food.manufacturer ?? '-'),
                  _buildInfoItem('批次', food.batchNumber ?? '-'),
                  _buildInfoItem(
                    '生产日期',
                    _formatProductionDate(food.createdAt, food.expiresAt),
                  ),
                  _buildInfoItem('保质期', food.shelfLife ?? '-'),
                ],
              ),
            );
          },
        ),
      );
    });
  }

  String _formatProductionDate(String? createdAt, String? expiresAt) {
    if (createdAt == null || createdAt.isEmpty) {
      return '-';
    }
    if (expiresAt == null || expiresAt.isEmpty) {
      return '$createdAt 至 无固定期限';
    }
    return '$createdAt 至 $expiresAt';
  }

  Widget _buildInfoItem(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.spacingSmall,
        vertical: AppConstants.spacingXSmall,
      ),
      decoration: const BoxDecoration(color: Color(0xFFF1F6FF)),
      child: Row(
        children: [
          SizedBox(
            width: 65,
            child: Text(
              label,
              style: const TextStyle(fontSize: 14, color: Color(0xFF999999)),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 14, color: Color(0xFF333333)),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}
