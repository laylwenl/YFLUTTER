import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/realtime_enforcement_controller.dart';

/// 控制面板组件 - 底部横向排列
class ControlPanelWidget extends StatelessWidget {
  final RealtimeEnforcementController controller;

  const ControlPanelWidget({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          bottom: MediaQuery.of(context).padding.bottom + 30,
          top: 30,
        ),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [
              Colors.black.withValues(alpha: 0.6),
              Colors.transparent,
            ],
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            // 拍照按钮
            _buildControlButton(
              icon: Icons.camera_alt,
              label: '拍照',
              onTap: controller.takePhoto,
            ),

            // 录像按钮
            Obx(() => _buildControlButton(
                  icon: controller.isRecordingVideo.value
                      ? Icons.stop
                      : Icons.videocam,
                  label: controller.isRecordingVideo.value 
                      ? controller.videoFormatDuration
                      : '录像',
                  color: controller.isRecordingVideo.value
                      ? Colors.red
                      : Colors.white,
                  onTap: controller.toggleVideoRecording,
                )),

            // 录音按钮
            Obx(() => _buildControlButton(
                  icon: controller.isRecordingAudio.value
                      ? Icons.stop
                      : Icons.mic,
                  label: controller.isRecordingAudio.value 
                      ? controller.audioFormatDuration
                      : '录音',
                  color: controller.isRecordingAudio.value
                      ? Colors.red
                      : Colors.white,
                  onTap: controller.toggleAudioRecording,
                )),

            // 切换摄像头按钮
            _buildControlButton(
              icon: Icons.flip_camera_ios,
              label: '切换',
              onTap: controller.toggleCamera,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    Color color = Colors.white,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.6),
              shape: BoxShape.circle,
              border: Border.all(color: color, width: 2),
            ),
            child: Icon(icon, color: color, size: 26),
          ),
          const SizedBox(height: 6),
          Container(
            constraints: const BoxConstraints(minWidth: 56),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: FontWeight.w500,
                shadows: [
                  Shadow(
                    color: Colors.black.withValues(alpha: 0.8),
                    blurRadius: 4,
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
