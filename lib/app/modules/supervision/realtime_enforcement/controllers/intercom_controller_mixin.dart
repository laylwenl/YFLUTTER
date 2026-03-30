import 'dart:convert';
import 'package:get/get.dart';
import '../../../../services/audio_player_service.dart';
import '../../../../services/audio_mode_service.dart';
import '../../../../services/websocket_service.dart';
import '../../../../core/utils/toast_util.dart';
import '../../../../core/utils/app_logger.dart';

/// 对讲管理 Mixin
/// 负责：对讲启动/停止、音频流播放、对讲地址解析、回声消除模式管理
mixin IntercomControllerMixin on GetxController {
  // 需要子类提供的服务
  AudioPlayerService get audioPlayerService;
  AudioModeService get audioModeService;
  WebSocketService get webSocketService;

  // 对讲状态
  final isTalking = false.obs;
  final talkStatus = ''.obs;

  // 防抖标志
  bool _isHandlingStartTalk = false;
  bool _isHandlingStopTalk = false;

  /// 处理对讲启动指令
  Future<void> handleStartTalk(Map<String, dynamic> message) async {
    // 防抖：如果正在处理对讲启动，忽略重复调用
    if (_isHandlingStartTalk) {
      return;
    }

    _isHandlingStartTalk = true;

    try {

      final data = message['data'] as Map<String, dynamic>?;
      if (data == null) {
        AppLogger.e('对讲指令数据为空');
        Get.snackbar('错误', '对讲指令格式错误');
        webSocketService.sendTalkStatus('error', errMsg: '对讲指令数据为空');
        return;
      }


      // 获取对讲地址
      final urls = data['urls'] as Map<String, dynamic>?;
      if (urls == null) {
        AppLogger.e('对讲地址为空');
        Get.snackbar('错误', '没有可用的对讲地址');
        webSocketService.sendTalkStatus('error', errMsg: '对讲地址为空');
        return;
      }


      // 打印每个字段的详细信息
      urls.forEach((key, value) {
        if (value is Map) {
        }
      });

      // 选择拉流URL（接收PC音频）
      final selectedPullUrl = _selectPullUrl(urls);

      if (selectedPullUrl == null) {
        AppLogger.e('没有可用的拉流地址');
        Get.snackbar('错误', '没有可用的对讲地址\n收到的字段: ${urls.keys.join(", ")}');
        webSocketService.sendTalkStatus('error', errMsg: '没有可用的拉流地址');
        return;
      }

      // 检查音频播放器是否已初始化
      if (!audioPlayerService.isInitialized.value) {
        AppLogger.w('音频播放器未初始化，尝试初始化...');

        // 尝试初始化（最多等待5秒）
        bool initialized = false;
        for (int i = 0; i < 50; i++) {
          await Future.delayed(const Duration(milliseconds: 100));
          if (audioPlayerService.isInitialized.value) {
            initialized = true;
            break;
          }
        }

        // 如果还是未初始化，手动调用初始化
        if (!initialized) {
          initialized = await audioPlayerService.initialize();
        }

        if (!initialized) {
          AppLogger.e('音频播放器初始化失败');
          ToastUtil.error('音频播放器初始化失败');
          webSocketService.sendTalkStatus('error', errMsg: '音频播放器初始化失败');
          return;
        }
      } else {
      }

      // 启用对讲模式（启用系统级AEC回声消除）
      await audioModeService.enableIntercomMode();

      // 开始播放音频流（接收调度中心的音频）

      // 🔧 优化1：先显示提示，减少用户感知延迟
      ToastUtil.success('对讲已开始');
      isTalking.value = true;
      talkStatus.value = '对讲中';

      // 🔧 优化2：立即发送状态到服务器，不等待播放成功
      webSocketService.sendTalkStatus('started');

      // 🔧 优化3：减少等待时间到 500ms，依赖原生层的重试机制
      await Future.delayed(const Duration(milliseconds: 500));

      final success = await audioPlayerService.startPlaying(selectedPullUrl);

      if (success) {
        // 播放成功后设置音量
        await audioPlayerService.setVolume(1.0);
      } else {
        AppLogger.e('对讲播放器启动失败: ${audioPlayerService.lastError.value}');
        AppLogger.w('但已通知用户对讲开始，依赖原生层自动恢复机制');

        // 🔧 优化4：播放失败不回滚状态，依赖原生层的自动恢复
        // 因为原生层有重试机制，可能会在1秒后自动恢复
        // 如果真的失败了，用户会听不到声音，可以手动重新开始对讲
      }
    } catch (e, stackTrace) {
      AppLogger.e('对讲过程异常', error: e, stackTrace: stackTrace);
      ToastUtil.error('对讲异常');
      webSocketService.sendTalkStatus('error', errMsg: e.toString());
    } finally {
      // 延迟重置标志
      Future.delayed(const Duration(milliseconds: 500), () {
        _isHandlingStartTalk = false;
      });
    }
  }

  /// 处理对讲停止指令
  Future<void> handleStopTalk() async {
    // 防抖：如果正在处理停止对讲，忽略重复调用
    if (_isHandlingStopTalk) {
      return;
    }

    // 如果已经不在对讲状态，也忽略
    if (!isTalking.value) {
      return;
    }

    _isHandlingStopTalk = true;

    try {
      // 停止音频播放
      if (audioPlayerService.isPlaying.value) {
        await audioPlayerService.stopPlaying();
      }

      isTalking.value = false;
      talkStatus.value = '';

      // 禁用对讲模式（恢复正常音频模式）
      await audioModeService.disableIntercomMode();

      // 发送对讲停止状态
      webSocketService.sendTalkStatus('stopped');

      ToastUtil.info('对讲已结束');
    } finally {
      // 延迟重置标志，避免服务器快速发送的重复消息
      Future.delayed(const Duration(milliseconds: 500), () {
        _isHandlingStopTalk = false;
      });
    }
  }

  /// 恢复对讲（用于生命周期恢复）
  Future<bool> resumeIntercom() async {
    if (isTalking.value && audioPlayerService.currentUrl != null) {

      // 先启用对讲模式（AEC）
      await audioModeService.enableIntercomMode();

      final success = await audioPlayerService.startPlaying(
        audioPlayerService.currentUrl!,
      );
      if (success) {
        return true;
      } else {
        AppLogger.e('对讲恢复失败');
        isTalking.value = false;
        talkStatus.value = '';
        // 恢复失败，禁用对讲模式
        await audioModeService.disableIntercomMode();
        return false;
      }
    }
    return false;
  }

  /// 选择拉流URL（使用与 Uniapp 相同的优先级）
  String? _selectPullUrl(Map<String, dynamic> urls) {
    String? selectedPullUrl;
    String pullProtocol = '';

    // 辅助函数：安全获取Map中的字符串值
    String? getMapUrl(dynamic data, String key) {
      if (data is Map) {
        final value = data[key];
        return value?.toString();
      }
      return null;
    }

    // 1. 优先 FLV (flv.url) - Uniapp 第一优先级
    final flvData = urls['flv'];
    if (flvData is Map) {
      final flvUrl = getMapUrl(flvData, 'url');
      if (flvUrl != null && flvUrl.isNotEmpty) {
        selectedPullUrl = flvUrl;
        pullProtocol = 'FLV (flv.url)';
      }
    }

    // 2. FLV 字符串格式
    if (selectedPullUrl == null && flvData is String && flvData.isNotEmpty) {
      selectedPullUrl = flvData;
      pullProtocol = 'FLV (flv字符串)';
    }

    // 3. pull_flv - Uniapp 第二优先级
    if (selectedPullUrl == null && urls['pull_flv'] != null) {
      selectedPullUrl = urls['pull_flv'].toString();
      pullProtocol = 'FLV (pull_flv)';
    }

    // 4. rtmp.pull_url - Uniapp 第三优先级
    final rtmpData = urls['rtmp'];
    if (selectedPullUrl == null && rtmpData is Map) {
      final rtmpPullUrl = getMapUrl(rtmpData, 'pull_url');
      if (rtmpPullUrl != null && rtmpPullUrl.isNotEmpty) {
        selectedPullUrl = rtmpPullUrl;
        pullProtocol = 'RTMP (rtmp.pull_url)';
      }
    }

    // 5. rtmp.url
    if (selectedPullUrl == null && rtmpData is Map) {
      final rtmpUrl = getMapUrl(rtmpData, 'url');
      if (rtmpUrl != null && rtmpUrl.isNotEmpty) {
        selectedPullUrl = rtmpUrl;
        pullProtocol = 'RTMP (rtmp.url)';
      }
    }

    // 6. pull_rtmp
    if (selectedPullUrl == null && urls['pull_rtmp'] != null) {
      selectedPullUrl = urls['pull_rtmp'].toString();
      pullProtocol = 'RTMP (pull_rtmp)';
    }

    // 7. HLS (延迟较高，最后选择)
    final hlsData = urls['hls'];
    if (selectedPullUrl == null && hlsData is Map) {
      final hlsUrl = getMapUrl(hlsData, 'url');
      if (hlsUrl != null && hlsUrl.isNotEmpty) {
        selectedPullUrl = hlsUrl;
        pullProtocol = 'HLS (hls.url)';
        AppLogger.w('拉流选择 HLS (hls.url)（延迟较高）: $selectedPullUrl');
      }
    }

    if (selectedPullUrl == null && hlsData is String && hlsData.isNotEmpty) {
      selectedPullUrl = hlsData;
      pullProtocol = 'HLS (hls字符串)';
      AppLogger.w('拉流选择 HLS (hls字符串)（延迟较高）: $selectedPullUrl');
    }

    if (selectedPullUrl == null && urls['pull_hls'] != null) {
      selectedPullUrl = urls['pull_hls'].toString();
      pullProtocol = 'HLS (pull_hls)';
      AppLogger.w('拉流选择 HLS (pull_hls)（延迟较高）: $selectedPullUrl');
    }

    if (selectedPullUrl != null) {
    }

    return selectedPullUrl;
  }

  /// 清理对讲资源
  void disposeIntercom() {

    // 停止对讲
    if (isTalking.value && audioPlayerService.isPlaying.value) {
      audioPlayerService.stopPlaying();
    }

    // 禁用对讲模式（恢复正常音频模式）
    if (isTalking.value) {
      audioModeService.disableIntercomMode();
    }
  }
}
