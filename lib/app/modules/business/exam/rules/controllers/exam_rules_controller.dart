import 'package:get/get.dart';
import '../../../../../core/services/storage_service.dart';
import '../../../../../data/models/exam/exam_list_model.dart';
import '../../../../../routes/app_pages.dart';
import '../widgets/exam_confirm_bottom_sheet.dart';
import '../../../../../core/utils/toast_util.dart';

class ExamRulesController extends GetxController {
  final Rx<ExamListItem?> examData = Rx<ExamListItem?>(null);
  final userCredits = 0.obs;
  final username = ''.obs;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>?;
    if (args != null) {
      examData.value = args['examData'] as ExamListItem?;
      userCredits.value = args['userCredits'] as int? ?? 0;
    }

    // 从本地存储获取用户名
    _loadUsername();
  }

  /// 从StorageService获取用户名
  Future<void> _loadUsername() async {
    try {
      final storage = await StorageService.getInstance();
      final userInfo = storage.getUserInfo();
      if (userInfo != null && userInfo['username'] != null) {
        username.value = userInfo['username'] as String;
      } else {
        username.value = '';
      }
    } catch (e) {
      username.value = '';
    }
  }

  /// 当前考试次数（已考次数）
  int get currentAttemptNo {
    return examData.value?.currentAttemptNo ?? 0;
  }

  /// 显示用：第几次考试（后端 attemptNo=已考次数，故 +1 为场次）
  int get displayAttemptNo {
    return currentAttemptNo + 1;
  }

  /// 剩余补考机会（不含本次）
  int get remainingAttempts {
    return examData.value?.remainingAttempts ?? 0;
  }

  /// 开始考试
  void startExam() async {
    if (examData.value == null) {
      ToastUtil.error('考试信息不存在');
      return;
    }

    final dialogContext = Get.context!;
    ExamConfirmBottomSheet.show(
      dialogContext,
      attemptNo: displayAttemptNo,
      remainingAttempts: remainingAttempts,
      onConfirm: () async {
        // 直接通过 Arguments 传递考试数据，不再使用 Repository 存储
        Get.toNamed(
          Routes.EXAM_PAPER,
          arguments: {
            'examData': examData.value,
            'examId': examData.value!.examInfo.id,
          },
        );
      },
    );
  }
}
