import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:rtmp_streaming/camera.dart';
import '../controllers/realtime_enforcement_controller.dart';
import '../widgets/watermark_widget.dart';
import '../widgets/control_panel_widget.dart';

class RealtimeEnforcementView extends GetView<RealtimeEnforcementController> {
  const RealtimeEnforcementView({super.key});

  @override
  Widget build(BuildContext context) {
    // 设置横屏模式
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);

    return Obx(
      () => PopScope(
        canPop: !controller.isDispatched.value,
        onPopInvokedWithResult: (bool didPop, dynamic result) {
          if (!didPop && controller.isDispatched.value) {
            // 如果正在调度，显示提示
            Get.snackbar(
              '无法返回',
              '调度中心正在调度，无法退出页面',
              backgroundColor: Colors.red.withValues(alpha: 0.8),
              colorText: Colors.white,
              duration: const Duration(seconds: 2),
              snackPosition: SnackPosition.TOP,
            );
          }
          // 注意：不需要在这里恢复竖屏，控制器的 onClose 会处理
        },
        child: Scaffold(
          backgroundColor: Colors.black,
          body: Obx(() {
            // 如果初始化失败，显示空白（即将返回首页）
            if (controller.isInitializationFailed.value) {
              return Container(
                color: Colors.black,
                child: Center(
                  child: Text(
                    '正在返回...',
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ),
              );
            }

            // 显示加载状态
            if (!controller.isCameraInitialized.value) {
              return Container(
                color: Colors.black,
                child: SafeArea(
                  child: Stack(
                    children: [
                      // 主加载区域
                      Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 3,
                            ),
                            const SizedBox(height: 24),
                            Text(
                              '正在初始化相机...',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              '首次启动可能需要10-15秒',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '请耐心等待...',
                              style: TextStyle(
                                color: Colors.white54,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // 返回按钮
                      Positioned(
                        top: 10,
                        left: 20,
                        child: GestureDetector(
                          onTap: () {
                            // 检查是否正在调度
                            if (controller.isDispatched.value) {
                              Get.snackbar(
                                '无法返回',
                                '调度中心正在调度，无法退出页面',
                                backgroundColor: Colors.red.withValues(
                                  alpha: 0.8,
                                ),
                                colorText: Colors.white,
                                duration: const Duration(seconds: 2),
                                snackPosition: SnackPosition.TOP,
                              );
                            } else {
                              Get.back();
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.5),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              Icons.arrow_back,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            // 相机已初始化，显示正常界面
            return Stack(
              children: [
                // 相机预览（全屏显示）
                Positioned.fill(child: _buildCameraPreview()),

                // 顶部水印信息
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: WatermarkWidget(controller: controller),
                ),

                // 右侧控制面板
                ControlPanelWidget(controller: controller),

                // 右上角状态指示点
                Positioned(
                  top: MediaQuery.of(context).padding.top + 10,
                  right: 20,
                  child: _buildStatusIndicators(),
                ),

                // 返回按钮
                Positioned(
                  top: MediaQuery.of(context).padding.top + 10,
                  left: 20,
                  child: GestureDetector(
                    onTap: () {
                      // 检查是否正在调度
                      if (controller.isDispatched.value) {
                        Get.snackbar(
                          '无法返回',
                          '调度中心正在调度，无法退出页面',
                          backgroundColor: Colors.red.withValues(alpha: 0.8),
                          colorText: Colors.white,
                          duration: const Duration(seconds: 2),
                          snackPosition: SnackPosition.TOP,
                        );
                      } else {
                        Get.back();
                      }
                    },
                    child: Icon(
                      Icons.arrow_back,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }

  // 构建状态指示器（右上角的点点）
  Widget _buildStatusIndicators() {
    // 推流状态指示点 - 无背景，直接显示
    return Obx(() {
      final isPushing = controller.isPushing.value;
      return _buildStatusDot(
        color: isPushing ? Colors.red : Colors.white,
        isBlinking: isPushing,
      );
    });
  }

  // 构建单个状态指示点
  Widget _buildStatusDot({required Color color, required bool isBlinking}) {
    if (!isBlinking) {
      // 不闪烁时显示静态点
      return Container(
        width: 12,
        height: 12,
        decoration: BoxDecoration(shape: BoxShape.circle, color: color),
      );
    }

    // 闪烁时使用动画
    return _BlinkingDot(color: color);
  }

  // 构建相机预览
  Widget _buildCameraPreview() {
    final cameraController = controller.cameraController;

    // 如果正在恢复，显示恢复中界面
    return Obx(() {
      if (controller.isRecovering.value) {
        return Container(
          color: Colors.black,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 3,
                ),
                const SizedBox(height: 24),
                Text(
                  '正在恢复相机...',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  '请稍候',
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
          ),
        );
      }

      if (cameraController != null &&
          (cameraController.value.isInitialized ?? false)) {
        // 获取相机预览的宽高比
        final aspectRatio = cameraController.value.aspectRatio;

        return LayoutBuilder(
          builder: (context, constraints) {
            // 计算适配横屏的尺寸
            final screenWidth = constraints.maxWidth;
            final screenHeight = constraints.maxHeight;
            final screenAspectRatio = screenWidth / screenHeight;

            // 相机预览需要旋转以适配横屏
            // 对于大多数手机相机，预览是竖向的，需要旋转90度
            return Center(
              child: AspectRatio(
                aspectRatio: screenAspectRatio,
                child: ClipRect(
                  child: OverflowBox(
                    alignment: Alignment.center,
                    child: FittedBox(
                      fit: BoxFit.cover,
                      child: SizedBox(
                        width: screenWidth,
                        height: screenWidth / aspectRatio,
                        child: CameraPreview(cameraController),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      }

      // 只有在真正无法使用相机时才显示此界面（不应该出现）
      return Container(
        color: Colors.black,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.refresh, size: 80, color: Colors.white38),
              const SizedBox(height: 20),
              Text(
                '相机初始化中',
                style: TextStyle(color: Colors.white70, fontSize: 18),
              ),
              const SizedBox(height: 10),
              Text(
                '请稍候...',
                style: TextStyle(color: Colors.white54, fontSize: 14),
              ),
            ],
          ),
        ),
      );
    });
  }
}

// 闪烁动画组件
class _BlinkingDot extends StatefulWidget {
  final Color color;

  const _BlinkingDot({required this.color});

  @override
  State<_BlinkingDot> createState() => _BlinkingDotState();
}

class _BlinkingDotState extends State<_BlinkingDot>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    )..repeat(reverse: true);

    _animation = Tween<double>(
      begin: 0.3,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: widget.color.withValues(alpha: _animation.value),
            boxShadow: [
              BoxShadow(
                color: widget.color.withValues(alpha: _animation.value * 0.5),
                blurRadius: 8,
                spreadRadius: 2,
              ),
            ],
          ),
        );
      },
    );
  }
}
