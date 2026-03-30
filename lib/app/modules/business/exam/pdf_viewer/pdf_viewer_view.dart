import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pdfx/pdfx.dart';
import 'package:internet_file/internet_file.dart';
import '../../../../widgets/index.dart';
import '../document_learn/controllers/document_learn_controller.dart';
import '../../../../core/utils/app_logger.dart';

class PdfViewerView extends StatefulWidget {
  const PdfViewerView({super.key});

  @override
  State<PdfViewerView> createState() => _PdfViewerViewState();
}

class _PdfViewerViewState extends State<PdfViewerView> {
  PdfController? _pdfController;
  bool isLoading = true;
  String? errorMessage;
  int currentPage = 1;
  int totalPages = 0;
  DocumentLearnController? controller;
  String? _currentPdfUrl;

  // 静态章节信息（不使用响应式）
  String courseName = '';
  String chapterTitle = '';
  bool hasChapters = false;

  @override
  void initState() {
    super.initState();

    final args = Get.arguments as Map<String, dynamic>?;
    final pdfUrl = args?['pdfUrl'] as String? ?? '';
    controller = args?['controller'] as DocumentLearnController?;

    // 获取静态章节信息
    courseName = args?['courseName'] as String? ?? '';
    chapterTitle = args?['chapterTitle'] as String? ?? '';
    hasChapters = args?['hasChapters'] as bool? ?? false;

    // 将当前实例保存到 controller，用于章节切换时更新
    if (controller != null) {
      controller!.pdfViewerState = this;
    }

    if (pdfUrl.isNotEmpty) {
      _initializePdf(pdfUrl);
    } else {
      setState(() {
        errorMessage = 'PDF 地址为空';
        isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    if (controller != null) {
      controller!.pdfViewerState = null;
    }
    _pdfController?.dispose();
    super.dispose();
  }

  Future<void> _initializePdf(String pdfUrl) async {
    if (pdfUrl.isEmpty) {
      if (mounted) {
        setState(() {
          errorMessage = 'PDF 地址为空';
          isLoading = false;
        });
      }
      return;
    }

    // 如果是同一个 URL 且 controller 存在,不重新加载
    if (pdfUrl == _currentPdfUrl && _pdfController != null) {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
      return;
    }

    if (mounted) {
      setState(() {
        isLoading = true;
        errorMessage = null;
        currentPage = 1;
        totalPages = 0;
      });
    }

    try {
      // 使用 InternetFile 从网络 URL 加载 PDF
      final document = PdfDocument.openData(InternetFile.get(pdfUrl));

      // 等待文档加载完成
      final loadedDoc = await document;

      if (mounted) {
        setState(() {
          _pdfController = PdfController(document: document);
          _currentPdfUrl = pdfUrl;
          totalPages = loadedDoc.pagesCount;
          isLoading = false;
        });
      }
    } catch (e, stackTrace) {
      String friendlyMessage = 'PDF文件加载失败';

      final errorStr = e.toString().toLowerCase();
      if (errorStr.contains('can\'t open file') ||
          errorStr.contains('cannot open')) {
        friendlyMessage = 'PDF文件无法打开，请检查文件是否存在或已损坏';
      } else if (errorStr.contains('network') ||
          errorStr.contains('connection')) {
        friendlyMessage = '网络连接失败，请检查网络后重试';
      } else if (errorStr.contains('timeout')) {
        friendlyMessage = '加载超时，请稍后重试';
      } else if (errorStr.contains('format') || errorStr.contains('invalid')) {
        friendlyMessage = 'PDF文件格式不正确或已损坏';
      }

      if (mounted) {
        setState(() {
          errorMessage = friendlyMessage;
          isLoading = false;
          _currentPdfUrl = null;
          _pdfController = null;
        });
      }

      AppLogger.e('PDF加载错误: $e', error: e, stackTrace: stackTrace);
    }
  }

  /// 更新章节信息并重新加载 PDF（用于章节切换）
  Future<void> switchChapter(String newPdfUrl, String newChapterTitle) async {
    if (!mounted || newPdfUrl.isEmpty) return;

    // 强制重新加载：先清除当前 URL 和 controller
    _currentPdfUrl = null;

    // 先释放旧的控制器
    final oldController = _pdfController;
    _pdfController = null;

    setState(() {
      chapterTitle = newChapterTitle;
      isLoading = true;
      errorMessage = null;
    });

    // 等待一帧，确保 UI 更新
    await Future.delayed(const Duration(milliseconds: 50));
    oldController?.dispose();

    // 重新加载新的 PDF
    await _initializePdf(newPdfUrl);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBar(
        titleWidget: Text(
          hasChapters && chapterTitle.isNotEmpty
              ? '$courseName-$chapterTitle'
              : courseName.isNotEmpty
              ? courseName
              : 'PDF 查看',
          style: const TextStyle(fontSize: 16),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        title: '',
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, size: 20),
          onPressed: () => Get.back(),
        ),
        actions: [
          // 当前章节学习进度（实时更新）
          if (controller != null)
            Obx(
              () => Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  margin: const EdgeInsets.only(right: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF667EEA).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${controller!.currentChapterProgress}%',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF667EEA),
                    ),
                  ),
                ),
              ),
            ),
          // 章节选择按钮
          if (controller != null && hasChapters)
            IconButton(
              icon: const Icon(Icons.list, size: 24),
              onPressed: () {
                controller!.showChapterSelector(context);
              },
            ),
          // PDF 页码
          if (totalPages > 0)
            Center(
              child: Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Text(
                  '$currentPage/$totalPages',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF666666),
                  ),
                ),
              ),
            ),
        ],
      ),
      body: Stack(
        children: [
          if (_pdfController != null && errorMessage == null)
            PdfView(
              controller: _pdfController!,
              onPageChanged: (page) {
                setState(() {
                  currentPage = page;
                });
              },
              onDocumentLoaded: (document) {
                setState(() {
                  totalPages = document.pagesCount;
                });
              },
              onDocumentError: (error) {
                setState(() {
                  errorMessage = 'PDF文件无法打开，请检查文件是否存在或已损坏';
                  isLoading = false;
                  _pdfController = null;
                });
              },
            ),
          if (isLoading && errorMessage == null)
            const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text(
                    '正在加载 PDF...',
                    style: TextStyle(fontSize: 14, color: Color(0xFF666666)),
                  ),
                ],
              ),
            ),
          if (errorMessage != null)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 64,
                      color: Color(0xFFEF4444),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'PDF 加载失败',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1F2937),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      errorMessage!,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF6B7280),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        TextButton(
                          onPressed: () {
                            final args = Get.arguments as Map<String, dynamic>?;
                            final pdfUrl = args?['pdfUrl'] as String? ?? '';
                            if (pdfUrl.isNotEmpty) {
                              _initializePdf(pdfUrl);
                            }
                          },
                          style: TextButton.styleFrom(
                            foregroundColor: const Color(0xFF667EEA),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 12,
                            ),
                          ),
                          child: const Text(
                            '重新加载',
                            style: TextStyle(fontSize: 16),
                          ),
                        ),
                        const SizedBox(width: 16),
                        TextButton(
                          onPressed: () {
                            // 返回两次并传递 error 标记，避免触发学习进度处理
                            Get.back(result: 'error');
                            Get.back();
                          },
                          style: TextButton.styleFrom(
                            foregroundColor: const Color(0xFF6B7280),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 12,
                            ),
                          ),
                          child: const Text(
                            '返回',
                            style: TextStyle(fontSize: 16),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
