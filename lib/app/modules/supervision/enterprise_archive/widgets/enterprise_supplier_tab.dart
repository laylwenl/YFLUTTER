import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../data/models/supplier_model.dart';
import '../../../../data/repositories/enterprise_repository.dart';
import '../../../../widgets/index.dart';
import '../../../../core/utils/toast_util.dart';

class EnterpriseSupplierTab extends StatefulWidget {

  const EnterpriseSupplierTab({required this.enterpriseId, super.key});
  final int enterpriseId;

  @override
  State<EnterpriseSupplierTab> createState() => _EnterpriseSupplierTabState();
}

class _EnterpriseSupplierTabState extends State<EnterpriseSupplierTab> {
  final EnterpriseRepository _repository = EnterpriseRepository();
  final supplierList = <SupplierModel>[].obs;
  final isLoading = false.obs;

  @override
  void initState() {
    super.initState();
    _fetchSupplierList();
  }

  Future<void> _fetchSupplierList() async {
    isLoading.value = true;
    try {
      final result = await _repository.getEnterpriseSupplierList(
        enterpriseId: widget.enterpriseId,
        pageNum: 1,
        pageSize: 100,
      );
      supplierList.value = result.list;
    } on ApiException catch (e) {
      ToastUtil.error(e.message);
    } catch (e) {
      ToastUtil.error('获取供应商列表失败');
    } finally {
      isLoading.value = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      if (supplierList.isEmpty) {
        return const Center(child: CommonEmptyState(title: '暂无供应商数据'));
      }

      return ListView.builder(
        padding: const EdgeInsets.all(AppConstants.spacingMedium),
        itemCount: supplierList.length,
        itemBuilder: (context, index) {
          final supplier = supplierList[index];
          return CommonCard(
            title: supplier.name,
            onTap: () {
              Get.toNamed(
                '/shared/supplier-detail',
                arguments: {
                  'supplierId': supplier.id,
                  'readOnly': true, // 只读模式，不显示修改删除按钮
                },
              );
            },
            content: Column(
              children: [
                _buildInfoItem('统一社会信用代码', supplier.creditCode ?? '-'),
                _buildInfoItem('联系人', supplier.legalPersonName ?? '-'),
                _buildInfoItem('联系电话', supplier.contactNumber ?? '-'),
                _buildInfoItem('成立日期', supplier.establishedAt ?? '-'),
              ],
            ),
            footer:
                supplier.businessAddress != null &&
                    supplier.businessAddress!.isNotEmpty
                ? Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppConstants.spacingSmall,
                      vertical: AppConstants.spacingSmall,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          '地址: ',
                          style: TextStyle(
                            fontSize: 14,
                            color: Color(0xFF999999),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            supplier.businessAddress!,
                            style: const TextStyle(
                              fontSize: 14,
                              color: Color(0xFF666666),
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                : null,
          );
        },
      );
    });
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
            width: 110,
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
