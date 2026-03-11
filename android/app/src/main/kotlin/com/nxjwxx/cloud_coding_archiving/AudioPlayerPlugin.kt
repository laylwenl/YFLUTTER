package com.nxjwxx.cloud_coding_archiving

import android.content.Context
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * 音频流播放器插件
 * 使用原生 ExoPlayer 播放实时音频流（RTMP/FLV/HLS）
 */
class AudioPlayerPlugin : FlutterPlugin, MethodChannel.MethodCallHandler {
    
    private lateinit var channel: MethodChannel
    private var audioStreamPlayer: AudioStreamPlayer? = null
    private var context: Context? = null
    
    companion object {
        private const val CHANNEL_NAME = "com.nxjwxx.cloud_coding_archiving/audio_player"
        private const val TAG = "AudioPlayerPlugin"
    }
    
    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        android.util.Log.d(TAG, "插件附加到引擎")
        
        context = binding.applicationContext
        channel = MethodChannel(binding.binaryMessenger, CHANNEL_NAME)
        channel.setMethodCallHandler(this)
        
        android.util.Log.d(TAG, "✅ 音频播放器插件已注册")
    }
    
    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        android.util.Log.d(TAG, "插件从引擎分离")
        
        channel.setMethodCallHandler(null)
        audioStreamPlayer?.dispose()
        audioStreamPlayer = null
        context = null
    }
    
    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        android.util.Log.d(TAG, "收到方法调用: ${call.method}")
        
        when (call.method) {
            "initialize" -> {
                handleInitialize(result)
            }
            "startPlaying" -> {
                val url = call.argument<String>("url")
                if (url != null) {
                    handleStartPlaying(url, result)
                } else {
                    result.error("INVALID_ARGUMENT", "URL 不能为空", null)
                }
            }
            "stopPlaying" -> {
                handleStopPlaying(result)
            }
            "setVolume" -> {
                val volume = call.argument<Double>("volume")
                if (volume != null) {
                    handleSetVolume(volume.toFloat(), result)
                } else {
                    result.error("INVALID_ARGUMENT", "音量值不能为空", null)
                }
            }
            "isPlaying" -> {
                handleIsPlaying(result)
            }
            "dispose" -> {
                handleDispose(result)
            }
            else -> {
                result.notImplemented()
            }
        }
    }
    
    private fun handleInitialize(result: MethodChannel.Result) {
        try {
            android.util.Log.d(TAG, "初始化音频播放器...")
            
            if (context == null) {
                result.error("NO_CONTEXT", "Context 未初始化", null)
                return
            }
            
            audioStreamPlayer = AudioStreamPlayer(context!!)
            val success = audioStreamPlayer!!.initialize()
            
            if (success) {
                android.util.Log.d(TAG, "✅ 音频播放器初始化成功")
                result.success(true)
            } else {
                android.util.Log.e(TAG, "❌ 音频播放器初始化失败")
                result.error("INIT_FAILED", "音频播放器初始化失败", null)
            }
        } catch (e: Exception) {
            android.util.Log.e(TAG, "初始化异常: ${e.message}", e)
            result.error("INIT_ERROR", e.message, null)
        }
    }
    
    private fun handleStartPlaying(url: String, result: MethodChannel.Result) {
        try {
            android.util.Log.d(TAG, "开始播放: $url")
            
            if (audioStreamPlayer == null) {
                result.error("NOT_INITIALIZED", "播放器未初始化", null)
                return
            }
            
            val success = audioStreamPlayer!!.startPlaying(url)
            
            if (success) {
                android.util.Log.d(TAG, "✅ 播放已启动")
                result.success(true)
            } else {
                android.util.Log.e(TAG, "❌ 播放启动失败")
                result.error("PLAY_FAILED", "播放启动失败", null)
            }
        } catch (e: Exception) {
            android.util.Log.e(TAG, "播放异常: ${e.message}", e)
            result.error("PLAY_ERROR", e.message, null)
        }
    }
    
    private fun handleStopPlaying(result: MethodChannel.Result) {
        try {
            android.util.Log.d(TAG, "停止播放")
            
            if (audioStreamPlayer == null) {
                result.success(true)
                return
            }
            
            val success = audioStreamPlayer!!.stopPlaying()
            
            if (success) {
                android.util.Log.d(TAG, "✅ 播放已停止")
                result.success(true)
            } else {
                android.util.Log.e(TAG, "❌ 停止播放失败")
                result.error("STOP_FAILED", "停止播放失败", null)
            }
        } catch (e: Exception) {
            android.util.Log.e(TAG, "停止播放异常: ${e.message}", e)
            result.error("STOP_ERROR", e.message, null)
        }
    }
    
    private fun handleSetVolume(volume: Float, result: MethodChannel.Result) {
        try {
            android.util.Log.d(TAG, "设置音量: $volume")
            
            if (audioStreamPlayer == null) {
                result.error("NOT_INITIALIZED", "播放器未初始化", null)
                return
            }
            
            val success = audioStreamPlayer!!.setVolume(volume)
            
            if (success) {
                result.success(true)
            } else {
                result.error("VOLUME_FAILED", "设置音量失败", null)
            }
        } catch (e: Exception) {
            android.util.Log.e(TAG, "设置音量异常: ${e.message}", e)
            result.error("VOLUME_ERROR", e.message, null)
        }
    }
    
    private fun handleIsPlaying(result: MethodChannel.Result) {
        try {
            val isPlaying = audioStreamPlayer?.isPlaying() ?: false
            result.success(isPlaying)
        } catch (e: Exception) {
            android.util.Log.e(TAG, "获取播放状态异常: ${e.message}", e)
            result.error("STATUS_ERROR", e.message, null)
        }
    }
    
    private fun handleDispose(result: MethodChannel.Result) {
        try {
            android.util.Log.d(TAG, "释放资源")
            
            audioStreamPlayer?.dispose()
            audioStreamPlayer = null
            
            android.util.Log.d(TAG, "✅ 资源已释放")
            result.success(true)
        } catch (e: Exception) {
            android.util.Log.e(TAG, "释放资源异常: ${e.message}", e)
            result.error("DISPOSE_ERROR", e.message, null)
        }
    }
}
