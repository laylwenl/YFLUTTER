import 'package:get/get.dart';
import '../../../../../core/network/api_exception.dart';
import '../../../../../data/models/exam_model.dart';
import '../../../../../data/repositories/exam_repository.dart';
import '../../../../../widgets/index.dart';

class NoticeDetailController extends GetxController {
  final ExamRepository _repository = ExamRepository();

  final notice = Rx<NoticeAnnouncement?>(null);
  final isLoading = false.obs;
  final imageLoadFailed = false.obs; // 图片加载失败标记

  int? noticeId;
  String noticeType = 'notice'; // notice, policy

  @override
  void onInit() {
    super.onInit();

    // 从路由参数获取ID和类型
    final args = Get.arguments as Map<String, dynamic>?;
    if (args != null) {
      noticeId = args['id'] as int?;
      noticeType = args['type'] as String? ?? 'notice';
    }

    if (noticeId != null) {
      fetchDetail();
    }
  }

  /// 获取详情
  Future<void> fetchDetail() async {
    if (noticeId == null) return;

    isLoading.value = true;
    imageLoadFailed.value = false; // 重置图片加载失败标记
    try {
      NoticeAnnouncement result;
      if (noticeType == 'policy') {
        // 政策法规
        result = await _repository.getPolicyDetail(noticeId!);
      } else {
        // 通知公告
        result = await _repository.getNoticeDetail(noticeId!);
      }
      notice.value = result;
    } on ApiException catch (e) {
      Get.snackbar('错误', e.message);
    } catch (e) {
      Get.snackbar('错误', '获取详情失败');
    } finally {
      isLoading.value = false;
    }
  }

  /// 预览图片
  void previewImage(String imageUrl) {
    Get.to(
      () => ImagePreview(imageUrl: imageUrl),
      transition: Transition.fadeIn,
    );
  }
}
