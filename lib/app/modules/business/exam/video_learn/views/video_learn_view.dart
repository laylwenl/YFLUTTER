import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:video_player/video_player.dart';
import '../controllers/video_learn_controller.dart';

class VideoLearnView extends StatelessWidget {
  const VideoLearnView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<VideoLearnController>();

    // 设置全屏和横竖屏
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);

    return PopScope(
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          // 退出时恢复系统UI和屏幕方向
          SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
          SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
        }
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          children: [
            // 视频播放器主体
            Obx(() {
              // 显示加载状态
              if (controller.isLoading.value) {
                return const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                      SizedBox(height: 16),
                      Text(
                        '正在加载课程...',
                        style: TextStyle(fontSize: 16, color: Colors.white),
                      ),
                    ],
                  ),
                );
              }

              // 显示错误
              if (controller.videoError.value.isNotEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          size: 64,
                          color: Colors.white70,
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          '视频加载失败',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          controller.videoError.value,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.white70,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                );
              }

              // 显示视频播放器
              if (controller.isVideoInitialized.value &&
                  controller.videoController != null) {
                return Center(
                  child: AspectRatio(
                    aspectRatio: controller.videoController!.value.aspectRatio,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        VideoPlayer(controller.videoController!),
                        // 自定义控制层
                        _CustomVideoControls(controller: controller),
                        // 底部时长进度
                        Positioned(
                          bottom: 0,
                          left: 0,
                          right: 0,
                          child: _VideoProgressBar(controller: controller),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return const Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              );
            }),
            // 顶部控制栏
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.7),
                      Colors.transparent,
                    ],
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 8,
                    ),
                    child: Row(
                      children: [
                        // 返回按钮
                        IconButton(
                          icon: const Icon(Icons.arrow_back_ios, size: 20),
                          color: Colors.white,
                          onPressed: () {
                            SystemChrome.setEnabledSystemUIMode(
                              SystemUiMode.edgeToEdge,
                            );
                            SystemChrome.setPreferredOrientations([
                              DeviceOrientation.portraitUp,
                            ]);
                            Get.back(result: {'updated': true});
                          },
                        ),
                        // 标题
                        Expanded(
                          child: Obx(() {
                            if (controller.course == null) {
                              return const Text(
                                '视频学习',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.white,
                                ),
                              );
                            }
                            final title =
                                controller.hasChapters &&
                                    controller.currentChapter != null
                                ? '${controller.course!.courseName}-${controller.currentChapter!.chapterTitle}'
                                : controller.course!.courseName;
                            return Text(
                              title,
                              style: const TextStyle(
                                fontSize: 16,
                                color: Colors.white,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            );
                          }),
                        ),
                        // 当前章节学习进度
                        Obx(
                          () => Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            margin: const EdgeInsets.only(right: 8),
                            decoration: BoxDecoration(
                              color: const Color(
                                0xFF667EEA,
                              ).withValues(alpha: 0.9),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '${controller.currentChapterProgress}%',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                        // 章节选择按钮
                        if (controller.hasChapters)
                          IconButton(
                            icon: const Icon(Icons.list, size: 24),
                            color: Colors.white,
                            onPressed: () {
                              controller.showChapterSelector(context);
                            },
                          ),
                        // 横竖屏切换按钮
                        Obx(
                          () => IconButton(
                            icon: Icon(
                              controller.isLandscape.value
                                  ? Icons.screen_rotation
                                  : Icons.fullscreen,
                              size: 24,
                            ),
                            color: Colors.white,
                            onPressed: controller.toggleOrientation,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 自定义视频控制层（禁用快进快退和倍速）
class _CustomVideoControls extends StatelessWidget {
  final VideoLearnController controller;

  const _CustomVideoControls({required this.controller});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // 点击切换播放/暂停
        if (controller.videoController!.value.isPlaying) {
          controller.videoController!.pause();
        } else {
          controller.videoController!.play();
        }
      },
      child: Container(
        color: Colors.transparent,
        child: Center(
          child: Obx(() {
            if (!controller.isPlaying.value) {
              return Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.black.withValues(alpha: 0.5),
                ),
                child: const Icon(
                  Icons.play_arrow,
                  size: 40,
                  color: Colors.white,
                ),
              );
            }
            return const SizedBox.shrink();
          }),
        ),
      ),
    );
  }
}

/// 视频进度条
class _VideoProgressBar extends StatelessWidget {
  final VideoLearnController controller;

  const _VideoProgressBar({required this.controller});

  String _formatTime(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final position = controller.videoPosition.value;
      final duration = controller.videoDuration.value;
      final progress = duration.inMilliseconds > 0
          ? position.inMilliseconds / duration.inMilliseconds
          : 0.0;

      return Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [Colors.black.withValues(alpha: 0.7), Colors.transparent],
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 进度条
            ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: LinearProgressIndicator(
                value: progress,
                backgroundColor: Colors.white.withValues(alpha: 0.3),
                valueColor: const AlwaysStoppedAnimation<Color>(
                  Color(0xFF3C7DFF),
                ),
                minHeight: 4,
              ),
            ),
            const SizedBox(height: 8),
            // 时间显示
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _formatTime(position),
                  style: const TextStyle(fontSize: 12, color: Colors.white),
                ),
                Text(
                  _formatTime(duration),
                  style: const TextStyle(fontSize: 12, color: Colors.white),
                ),
              ],
            ),
          ],
        ),
      );
    });
  }
}
