import 'package:get/get.dart';
import '../../../../core/mixins/pagination_mixin.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../data/models/supplier_model.dart';
import '../../../../data/repositories/enterprise_repository.dart';

class EnterpriseArchiveController extends GetxController
    with PaginationMixin<SupplierModel> {
  final EnterpriseRepository _repository = EnterpriseRepository();

  final selectedStatus = Rxn<String>(); // 选中的企业状态
  final enterpriseType = Rxn<String>(); // 企业类型（从路由参数获取）

  // 使用 Mixin 提供的 items 作为列表数据
  RxList<SupplierModel> get enterpriseList => items;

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

    // 使用 Mixin 的 loadList 方法
    loadList();
  }

  @override
  Future<(List<SupplierModel>, int)> fetchData({
    required int pageNum,
    required int pageSize,
    String? keyword,
    Map<String, dynamic>? extraParams,
  }) async {
    try {
      print(
        '企业档案列表 - 调用接口参数: pageNum=$pageNum, pageSize=$pageSize, name=$keyword, enterpriseStatus=${selectedStatus.value}, enterpriseType=${enterpriseType.value}',
      );
      final result = await _repository.getEnterpriseList(
        pageNum: pageNum,
        pageSize: pageSize,
        name: keyword,
        enterpriseStatus: selectedStatus.value,
        enterpriseType: enterpriseType.value,
      );

      return (result.list, result.total);
    } on ApiException catch (e) {
      Get.snackbar('错误', e.message);
      rethrow;
    } catch (e) {
      Get.snackbar('错误', '获取企业列表失败，请稍后重试');
      rethrow;
    }
  }

  // 保留原有的方法名，内部调用 Mixin 方法
  Future<void> fetchEnterpriseList({bool isRefresh = false}) async {
    await loadList(isRefresh: isRefresh);
  }

  Future<void> searchEnterprise(String keyword) async {
    await search(keyword);
  }

  Future<void> filterByStatus(String? status) async {
    selectedStatus.value = status;
    await refresh();
  }
}
