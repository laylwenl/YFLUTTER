import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:open_file/open_file.dart';
import 'package:bruno/bruno.dart';
import '../../../../../core/network/api_exception.dart';
import '../../../../../core/utils/toast_util.dart';
import '../../../../../data/models/exam_model.dart';
import '../../../../../data/repositories/exam_repository.dart';
import '../../../../../widgets/index.dart';
import '../../../../../core/utils/app_logger.dart';

class NoticeDetailController extends GetxController {
  final ExamRepository _repository = ExamRepository();

  final notice = Rx<NoticeAnnouncement?>(null);
  final isLoading = false.obs;
  final imageLoadFailed = false.obs; // 图片加载失败标记
  final attachments = <AttachmentModel>[].obs; // 附件列表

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

      // 获取附件列表
      await fetchAttachments();
    } on ApiException catch (e) {
      Get.snackbar('错误', e.message);
    } catch (e, stackTrace) {
      Get.snackbar('错误', '获取详情失败');
    } finally {
      isLoading.value = false;
    }
  }

  /// 获取附件列表
  Future<void> fetchAttachments() async {
    if (noticeId == null) return;

    try {
      // category: 1-通知公告, 2-政策法规
      final category = noticeType == 'policy' ? 2 : 1;
      final list = await _repository.getAttachments(
        category: category,
        relatedId: noticeId!,
      );
      attachments.value = list;
    } catch (e, stackTrace) {
      AppLogger.e('获取附件失败: $e', error: e, stackTrace: stackTrace);
      attachments.value = [];
    }
  }

  /// 下载附件
  Future<void> downloadAttachment(AttachmentModel attachment) async {
    if (attachment.fileId == null || attachment.fileId!.isEmpty) {
      ToastUtil.warning('缺少文件标识，无法下载');
      return;
    }

    final dialogContext = Get.context!;

    try {
      // 显示加载对话框
      BrnLoadingDialog.show(dialogContext, content: '正在检查文件...');

      // 下载文件（不自动打开）
      final result = await _repository.downloadAttachment(
        fileId: attachment.fileId!,
        fileName: attachment.displayName ?? attachment.fileName,
      );

      // 关闭加载对话框
      Navigator.of(dialogContext, rootNavigator: true).pop();

      if (result['success'] == true) {
        final filePath = result['filePath'] as String;
        final alreadyExists = result['alreadyExists'] == true;

        // 显示操作选择对话框
        BrnDialogManager.showConfirmDialog(
          dialogContext,
          title: alreadyExists ? '文件已存在' : '下载成功',
          message: alreadyExists ? '文件已存在，请选择操作' : '文件已保存，请选择操作',
          cancel: '查看位置',
          confirm: '打开文件',
          onConfirm: () async {
            Navigator.of(dialogContext, rootNavigator: true).pop();
            // 打开文件
            final openResult = await OpenFile.open(filePath);
            if (openResult.type == ResultType.noAppToOpen) {
              ToastUtil.warning('没有找到可以打开此文件的应用');
            } else if (openResult.type == ResultType.permissionDenied) {
              ToastUtil.error('没有权限打开文件');
            } else if (openResult.type == ResultType.fileNotFound) {
              ToastUtil.error('文件未找到');
            }
          },
          onCancel: () {
            Navigator.of(dialogContext, rootNavigator: true).pop();
            // 显示文件路径
            BrnDialogManager.showConfirmDialog(
              dialogContext,
              title: '文件位置',
              message: filePath,
              cancel: '关闭',
              confirm: '复制路径',
              onConfirm: () {
                Navigator.of(dialogContext, rootNavigator: true).pop();
                // 复制到剪贴板
                Clipboard.setData(ClipboardData(text: filePath));
                ToastUtil.success('路径已复制到剪贴板');
              },
              onCancel: () {
                Navigator.of(dialogContext, rootNavigator: true).pop();
              },
            );
          },
        );
      } else {
        ToastUtil.error(result['message'] ?? '下载失败');
      }
    } catch (e, stackTrace) {
      // 确保关闭加载对话框
      try {
        Navigator.of(dialogContext, rootNavigator: true).pop();
      } catch (_) {}
      ToastUtil.error('下载失败: $e');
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
