import 'package:get/get.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../data/models/supplier_model.dart';
import '../../../../data/repositories/enterprise_repository.dart';

class EnterpriseArchiveController extends GetxController {
  final EnterpriseRepository _repository = EnterpriseRepository();

  final enterpriseList = <SupplierModel>[].obs;
  final isLoading = false.obs;
  final isLoadingMore = false.obs;
  final hasMore = true.obs;
  final selectedStatus = Rxn<String>(); // 选中的企业状态
  final enterpriseType = Rxn<String>(); // 企业类型（从路由参数获取）

  int _pageNum = 1;
  final int _pageSize = 10;
  String _searchKeyword = '';

  @override
  void onInit() {
    super.onInit();

    // 从路由参数获取企业类型
    final args = Get.arguments;
    print('企业档案列表 - 接收到的参数: $args');
    if (args is Map<String, dynamic> && args['type'] != null) {
      enterpriseType.value = args['type'].toString();
      print('企业档案列表 - 企业类型: ${enterpriseType.value}');
    } else {
      print('企业档案列表 - 没有企业类型参数');
    }

    fetchEnterpriseList();
  }

  Future<void> fetchEnterpriseList({bool isRefresh = false}) async {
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
      print(
        '企业档案列表 - 调用接口参数: pageNum=$_pageNum, pageSize=$_pageSize, name=$_searchKeyword, enterpriseStatus=${selectedStatus.value}, enterpriseType=${enterpriseType.value}',
      );
      final result = await _repository.getEnterpriseList(
        pageNum: _pageNum,
        pageSize: _pageSize,
        name: _searchKeyword.isEmpty ? null : _searchKeyword,
        enterpriseStatus: selectedStatus.value,
        enterpriseType: enterpriseType.value, // 添加企业类型参数
      );

      if (isRefresh) {
        enterpriseList.value = result.list;
      } else {
        enterpriseList.addAll(result.list);
      }

      final loadedCount = enterpriseList.length;
      hasMore.value = loadedCount < result.total;

      if (hasMore.value) {
        _pageNum++;
      }
    } on ApiException catch (e) {
      Get.snackbar('错误', e.message);
    } catch (e) {
      Get.snackbar('错误', '获取企业列表失败，请稍后重试');
    } finally {
      isLoading.value = false;
      isLoadingMore.value = false;
    }
  }

  Future<void> searchEnterprise(String keyword) async {
    _searchKeyword = keyword;
    _pageNum = 1;
    hasMore.value = true;
    await fetchEnterpriseList(isRefresh: true);
  }

  Future<void> filterByStatus(String? status) async {
    selectedStatus.value = status;
    _pageNum = 1;
    hasMore.value = true;
    await fetchEnterpriseList(isRefresh: true);
  }

  void loadMore() {
    if (hasMore.value && !isLoadingMore.value) {
      fetchEnterpriseList();
    }
  }
}
