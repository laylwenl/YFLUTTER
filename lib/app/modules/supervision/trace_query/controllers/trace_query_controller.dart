import 'package:get/get.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../data/models/trace_models.dart';
import '../../../../data/repositories/trace_repository.dart';
import '../../../../controllers/auth_controller.dart';

class TraceQueryController extends GetxController {
  final TraceRepository _repository = TraceRepository();
  final AuthController _authController = Get.find<AuthController>();

  final searchKeyword = ''.obs;
  final enterpriseList = <EnterpriseItem>[].obs;
  final isLoading = false.obs;
  final isLoadingMore = false.obs;
  final hasMore = true.obs;

  int _pageNum = 1;
  final int _pageSize = 10;
  String _searchName = '';

  /// 根据角色获取企业类型过滤
  String? get enterpriseTypeFilter {
    final roleCode = _authController.userRoleCode;
    if (roleCode == null) return null;

    switch (roleCode) {
      case 'PRODUCTION_SUPERVISION':
        return '1'; // 生产企业
      case 'CIRCULATION_SUPERVISION':
        return '2'; // 流通企业
      case 'CATERING_SUPERVISION':
        return '3'; // 餐饮企业
      case 'MARKET_SUPERVISION':
      case 'SUPER_ADMIN':
        return null; // 查看所有
      default:
        return null;
    }
  }

  /// 搜索企业
  void handleSearch(String? keyword) {
    final searchText = (keyword ?? searchKeyword.value).trim();
    _searchName = searchText;
    _pageNum = 1;
    hasMore.value = true;
    fetchEnterpriseList(isRefresh: true);
  }

  /// 搜索内容变化
  void handleSearchChange(String value) {
    searchKeyword.value = value;
  }

  /// 清空搜索
  void handleSearchClear() {
    searchKeyword.value = '';
    _searchName = '';
    _pageNum = 1;
    hasMore.value = true;
    enterpriseList.clear();
  }

  /// 获取企业列表
  Future<void> fetchEnterpriseList({bool isRefresh = false}) async {
    // 如果没有搜索关键词，不进行查询
    if (_searchName.isEmpty) {
      enterpriseList.clear();
      return;
    }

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
      final result = await _repository.getEnterpriseList(
        pageNum: _pageNum,
        pageSize: _pageSize,
        name: _searchName.isEmpty ? null : _searchName,
        enterpriseType: enterpriseTypeFilter,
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

  /// 加载更多
  void loadMore() {
    if (hasMore.value && !isLoadingMore.value) {
      fetchEnterpriseList();
    }
  }

  /// 查看企业详情（跳转到企业档案详情）
  void viewEnterpriseDetail(EnterpriseItem enterprise) {
    Get.toNamed('/supervision/enterprise-detail', arguments: enterprise.id);
  }

  /// 追溯查询（跳转到追溯详情）
  void handleTraceClick(EnterpriseItem enterprise) {
    Get.toNamed('/supervision/trace-detail', arguments: enterprise.id);
  }
}
