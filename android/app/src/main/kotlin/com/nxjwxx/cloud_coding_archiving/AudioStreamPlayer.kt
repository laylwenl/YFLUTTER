package com.nxjwxx.food_app

import android.content.Context
import android.media.AudioAttributes
import android.media.AudioFocusRequest
import android.media.AudioManager
import android.os.Build
import androidx.media3.common.MediaItem
import androidx.media3.common.Player
import androidx.media3.exoplayer.ExoPlayer
import androidx.media3.exoplayer.rtsp.RtspMediaSource
import androidx.media3.datasource.DefaultHttpDataSource
import androidx.media3.exoplayer.source.ProgressiveMediaSource
import io.flutter.plugin.common.MethodChannel

/**
 * 原生 ExoPlayer 音频流播放器
 * 专门用于播放实时音频流（RTMP/FLV/HLS）
 */
class AudioStreamPlayer(private val context: Context) {
    
    private var exoPlayer: ExoPlayer? = null
    private var audioManager: AudioManager? = null
    private var audioFocusRequest: AudioFocusRequest? = null
    private var currentUrl: String? = null
    
    companion object {
        private const val TAG = "AudioStreamPlayer"
    }
    
    /**
     * 初始化播放器
     */
    fun initialize(): Boolean {
        return try {
            android.util.Log.d(TAG, "初始化 ExoPlayer...")
            
            // 获取 AudioManager
            audioManager = context.getSystemService(Context.AUDIO_SERVICE) as AudioManager
            
            // 创建 ExoPlayer
            exoPlayer = ExoPlayer.Builder(context)
                .build()
                .apply {
                    // 设置音量
                    volume = 1.0f
                    
                    // 监听播放状态
                    addListener(object : Player.Listener {
                        override fun onPlaybackStateChanged(playbackState: Int) {
                            when (playbackState) {
                                Player.STATE_IDLE -> {
                                    android.util.Log.d(TAG, "播放器状态: IDLE")
                                }
                                Player.STATE_BUFFERING -> {
                                    android.util.Log.d(TAG, "播放器状态: BUFFERING")
                                }
                                Player.STATE_READY -> {
                                    android.util.Log.d(TAG, "播放器状态: READY")
                                }
                                Player.STATE_ENDED -> {
                                    android.util.Log.d(TAG, "播放器状态: ENDED - 实时流不应该结束")
                                    // 🔧 关键修复：实时流不应该结束，如果结束了说明连接断开
                                    // 尝试重新播放
                                    if (currentUrl != null) {
                                        android.util.Log.d(TAG, "尝试重新连接实时流...")
                                        android.os.Handler(android.os.Looper.getMainLooper()).postDelayed({
                                            if (currentUrl != null) {
                                                startPlaying(currentUrl!!)
                                            }
                                        }, 1000)
                                    }
                                }
                            }
                        }
                        
                        override fun onIsPlayingChanged(isPlaying: Boolean) {
                            android.util.Log.d(TAG, "播放状态变化: isPlaying=$isPlaying")
                            // 🔧 关键修复：如果播放停止了，但 currentUrl 还在，说明异常停止
                            if (!isPlaying && currentUrl != null) {
                                val state = exoPlayer?.playbackState
                                android.util.Log.d(TAG, "检测到播放停止，当前状态: $state")
                                
                                // 如果不是 IDLE 状态（IDLE 是正常停止），都尝试恢复
                                if (state != Player.STATE_IDLE) {
                                    android.util.Log.w(TAG, "⚠️ 播放异常停止（状态=$state），尝试恢复...")
                                    android.os.Handler(android.os.Looper.getMainLooper()).postDelayed({
                                        if (currentUrl != null && !isPlaying()) {
                                            android.util.Log.d(TAG, "执行播放恢复...")
                                            // 如果是 BUFFERING 状态卡住了，重新连接
                                            if (exoPlayer?.playbackState == Player.STATE_BUFFERING) {
                                                android.util.Log.d(TAG, "BUFFERING 状态卡住，重新连接...")
                                                startPlaying(currentUrl!!)
                                            } else {
                                                // 其他情况，尝试恢复播放
                                                exoPlayer?.playWhenReady = true
                                            }
                                        }
                                    }, 1000)  // 🔧 改为1秒，更快恢复
                                }
                            }
                        }
                        
                        override fun onPlayerError(error: androidx.media3.common.PlaybackException) {
                            android.util.Log.e(TAG, "播放错误: ${error.message}", error)
                            // 🔧 关键修复：播放出错时尝试重新连接
                            if (currentUrl != null) {
                                android.util.Log.d(TAG, "播放出错，1秒后尝试重新连接...")
                                android.os.Handler(android.os.Looper.getMainLooper()).postDelayed({
                                    if (currentUrl != null) {
                                        startPlaying(currentUrl!!)
                                    }
                                }, 1000)
                            }
                        }
                    })
                }
            
            android.util.Log.d(TAG, "✅ ExoPlayer 初始化成功")
            true
        } catch (e: Exception) {
            android.util.Log.e(TAG, "❌ ExoPlayer 初始化失败: ${e.message}", e)
            false
        }
    }
    
    /**
     * 请求音频焦点（使用 GAIN 永久获取焦点）
     */
    private fun requestAudioFocus(): Boolean {
        return try {
            android.util.Log.d(TAG, "请求音频焦点...")
            
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                val audioAttributes = AudioAttributes.Builder()
                    .setUsage(AudioAttributes.USAGE_VOICE_COMMUNICATION)
                    .setContentType(AudioAttributes.CONTENT_TYPE_SPEECH)
                    .setFlags(AudioAttributes.FLAG_AUDIBILITY_ENFORCED)
                    .build()
                
                // 🔧 修复：使用 AUDIOFOCUS_GAIN 而不是 AUDIOFOCUS_GAIN_TRANSIENT
                // 避免被视频推流抢占音频焦点，导致对讲音频变成滋滋声
                audioFocusRequest = AudioFocusRequest.Builder(AudioManager.AUDIOFOCUS_GAIN)
                    .setAudioAttributes(audioAttributes)
                    .setWillPauseWhenDucked(false)
                    .setAcceptsDelayedFocusGain(false)  // 不接受延迟焦点
                    .setOnAudioFocusChangeListener { focusChange ->
                        android.util.Log.d(TAG, "⚠️ 音频焦点变化: $focusChange")
                        when (focusChange) {
                            AudioManager.AUDIOFOCUS_GAIN -> {
                                android.util.Log.d(TAG, "✅ 获得音频焦点 - 恢复播放")
                                exoPlayer?.volume = 1.0f
                                // 如果播放器暂停了，恢复播放
                                if (exoPlayer?.playWhenReady == false) {
                                    exoPlayer?.playWhenReady = true
                                }
                            }
                            AudioManager.AUDIOFOCUS_LOSS_TRANSIENT_CAN_DUCK -> {
                                android.util.Log.d(TAG, "⚠️ 音频焦点暂时丢失（可降低音量）- 强制保持音量")
                                // 🔧 关键修复：不降低音量，强制保持对讲清晰
                                exoPlayer?.volume = 1.0f
                                // 确保继续播放
                                if (exoPlayer?.playWhenReady == false) {
                                    exoPlayer?.playWhenReady = true
                                }
                            }
                            AudioManager.AUDIOFOCUS_LOSS_TRANSIENT -> {
                                android.util.Log.d(TAG, "⚠️ 音频焦点暂时丢失 - 强制继续播放")
                                // 🔧 关键修复：不暂停播放，强制继续对讲
                                exoPlayer?.volume = 1.0f
                                if (exoPlayer?.playWhenReady == false) {
                                    exoPlayer?.playWhenReady = true
                                }
                            }
                            AudioManager.AUDIOFOCUS_LOSS -> {
                                android.util.Log.d(TAG, "❌ 音频焦点永久丢失 - 尝试重新获取焦点")
                                // 🔧 关键修复：不立即停止，尝试重新获取焦点
                                requestAudioFocus()
                                exoPlayer?.volume = 1.0f
                                if (exoPlayer?.playWhenReady == false) {
                                    exoPlayer?.playWhenReady = true
                                }
                            }
                        }
                    }
                    .build()
                
                val result = audioManager?.requestAudioFocus(audioFocusRequest!!)
                val granted = result == AudioManager.AUDIOFOCUS_REQUEST_GRANTED
                android.util.Log.d(TAG, "音频焦点请求结果: ${if (granted) "成功" else "失败"}")
                granted
            } else {
                @Suppress("DEPRECATION")
                val result = audioManager?.requestAudioFocus(
                    null,
                    AudioManager.STREAM_VOICE_CALL,
                    AudioManager.AUDIOFOCUS_GAIN_TRANSIENT
                )
                val granted = result == AudioManager.AUDIOFOCUS_REQUEST_GRANTED
                android.util.Log.d(TAG, "音频焦点请求结果: ${if (granted) "成功" else "失败"}")
                granted
            }
        } catch (e: Exception) {
            android.util.Log.e(TAG, "请求音频焦点失败: ${e.message}", e)
            false
        }
    }
    
    /**
     * 释放音频焦点
     */
    private fun abandonAudioFocus() {
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                audioFocusRequest?.let {
                    audioManager?.abandonAudioFocusRequest(it)
                }
            } else {
                @Suppress("DEPRECATION")
                audioManager?.abandonAudioFocus(null)
            }
        } catch (e: Exception) {
            android.util.Log.e(TAG, "释放音频焦点失败: ${e.message}", e)
        }
    }
    
    /**
     * 开始播放音频流（带重试机制）
     * 模拟 Uniapp 原生播放器的重试行为
     */
    fun startPlaying(url: String): Boolean {
        return try {
            android.util.Log.d(TAG, "========== 开始播放音频流 ==========")
            android.util.Log.d(TAG, "URL: $url")
            
            if (exoPlayer == null) {
                android.util.Log.e(TAG, "❌ 播放器未初始化")
                return false
            }
            
            // 如果正在播放，先停止
            if (currentUrl != null) {
                android.util.Log.d(TAG, "停止当前播放...")
                stopPlaying()
                // 等待一下确保资源释放
                Thread.sleep(100)
            }
            
            currentUrl = url
            
            // 请求音频焦点（使用 GAIN 完全获取焦点）
            if (!requestAudioFocus()) {
                android.util.Log.w(TAG, "⚠️ 音频焦点请求失败，但继续播放")
            }
            
            // 设置音量为最大
            exoPlayer?.volume = 1.0f
            android.util.Log.d(TAG, "音量设置为: 1.0")
            
            // 🔄 重试机制：最多尝试 5 次，每次间隔 1 秒
            // 模拟 Uniapp 原生播放器的行为
            var success = false
            val maxRetries = 5
            
            for (attempt in 1..maxRetries) {
                android.util.Log.d(TAG, "尝试播放 (第 $attempt/$maxRetries 次)...")
                
                try {
                    // 创建 MediaItem
                    val mediaItem = MediaItem.fromUri(url)
                    
                    // 根据 URL 类型创建不同的 MediaSource
                    val mediaSource = when {
                        url.startsWith("rtsp://") -> {
                            android.util.Log.d(TAG, "使用 RTSP MediaSource")
                            RtspMediaSource.Factory()
                                .setTimeoutMs(5000)  // 单次尝试超时 5 秒
                                .createMediaSource(mediaItem)
                        }
                        url.startsWith("rtmp://") || url.contains(".flv") -> {
                            android.util.Log.d(TAG, "使用 Progressive MediaSource (RTMP/FLV)")
                            val dataSourceFactory = DefaultHttpDataSource.Factory()
                                .setUserAgent("ExoPlayer-AudioPlayer/1.0")
                                .setConnectTimeoutMs(5000)  // 单次尝试超时 5 秒
                                .setReadTimeoutMs(5000)
                                .setAllowCrossProtocolRedirects(true)
                            
                            ProgressiveMediaSource.Factory(dataSourceFactory)
                                .createMediaSource(mediaItem)
                        }
                        else -> {
                            android.util.Log.d(TAG, "使用默认 MediaSource")
                            val dataSourceFactory = DefaultHttpDataSource.Factory()
                                .setUserAgent("ExoPlayer-AudioPlayer/1.0")
                                .setConnectTimeoutMs(5000)
                                .setReadTimeoutMs(5000)
                                .setAllowCrossProtocolRedirects(true)
                            
                            ProgressiveMediaSource.Factory(dataSourceFactory)
                                .createMediaSource(mediaItem)
                        }
                    }
                    
                    // 设置 MediaSource 并准备
                    exoPlayer?.apply {
                        setMediaSource(mediaSource)
                        prepare()
                        playWhenReady = true
                    }
                    
                    // 等待一下看是否成功
                    Thread.sleep(1000)
                    
                    // 检查播放器状态
                    val playbackState = exoPlayer?.playbackState
                    if (playbackState == Player.STATE_READY || playbackState == Player.STATE_BUFFERING) {
                        android.util.Log.d(TAG, "✅ 播放器已启动成功 (第 $attempt 次尝试)")
                        success = true
                        break
                    } else {
                        android.util.Log.w(TAG, "⚠️ 播放器状态异常: $playbackState")
                        if (attempt < maxRetries) {
                            android.util.Log.d(TAG, "等待 1 秒后重试...")
                            Thread.sleep(1000)
                        }
                    }
                } catch (e: Exception) {
                    android.util.Log.e(TAG, "第 $attempt 次尝试失败: ${e.message}")
                    if (attempt < maxRetries) {
                        android.util.Log.d(TAG, "等待 1 秒后重试...")
                        Thread.sleep(1000)
                    } else {
                        throw e
                    }
                }
            }
            
            if (success) {
                android.util.Log.d(TAG, "✅ 播放器已启动，等待缓冲...")
            } else {
                android.util.Log.e(TAG, "❌ 播放失败：已尝试 $maxRetries 次")
            }
            
            success
        } catch (e: Exception) {
            android.util.Log.e(TAG, "❌ 播放失败: ${e.message}", e)
            false
        }
    }
    
    /**
     * 停止播放
     */
    fun stopPlaying(): Boolean {
        return try {
            android.util.Log.d(TAG, "========== 停止播放 ==========")
            
            exoPlayer?.apply {
                stop()
                clearMediaItems()
            }
            
            // 释放音频焦点
            abandonAudioFocus()
            
            currentUrl = null
            
            android.util.Log.d(TAG, "✅ 播放已停止")
            true
        } catch (e: Exception) {
            android.util.Log.e(TAG, "❌ 停止播放失败: ${e.message}", e)
            false
        }
    }
    
    /**
     * 设置音量
     */
    fun setVolume(volume: Float): Boolean {
        return try {
            exoPlayer?.volume = volume.coerceIn(0f, 1f)
            android.util.Log.d(TAG, "音量设置为: $volume")
            true
        } catch (e: Exception) {
            android.util.Log.e(TAG, "设置音量失败: ${e.message}", e)
            false
        }
    }
    
    /**
     * 获取播放状态
     */
    fun isPlaying(): Boolean {
        return exoPlayer?.isPlaying ?: false
    }
    
    /**
     * 释放资源
     */
    fun dispose() {
        try {
            android.util.Log.d(TAG, "释放 ExoPlayer 资源...")
            
            stopPlaying()
            exoPlayer?.release()
            exoPlayer = null
            
            android.util.Log.d(TAG, "✅ 资源已释放")
        } catch (e: Exception) {
            android.util.Log.e(TAG, "释放资源失败: ${e.message}", e)
        }
    }
}
