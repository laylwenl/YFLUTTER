package com.nxjwxx.cloud_coding_archiving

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
                                    android.util.Log.d(TAG, "播放器状态: ENDED")
                                }
                            }
                        }
                        
                        override fun onIsPlayingChanged(isPlaying: Boolean) {
                            android.util.Log.d(TAG, "播放状态变化: isPlaying=$isPlaying")
                        }
                        
                        override fun onPlayerError(error: androidx.media3.common.PlaybackException) {
                            android.util.Log.e(TAG, "播放错误: ${error.message}", error)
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
     * 请求音频焦点（使用 GAIN_TRANSIENT_MAY_DUCK 避免与推流冲突）
     */
    private fun requestAudioFocus(): Boolean {
        return try {
            android.util.Log.d(TAG, "请求音频焦点...")
            
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                val audioAttributes = AudioAttributes.Builder()
                    .setUsage(AudioAttributes.USAGE_VOICE_COMMUNICATION)
                    .setContentType(AudioAttributes.CONTENT_TYPE_SPEECH)
                    .build()
                
                audioFocusRequest = AudioFocusRequest.Builder(AudioManager.AUDIOFOCUS_GAIN_TRANSIENT_MAY_DUCK)
                    .setAudioAttributes(audioAttributes)
                    .setWillPauseWhenDucked(false)
                    .setOnAudioFocusChangeListener { focusChange ->
                        android.util.Log.d(TAG, "音频焦点变化: $focusChange")
                        when (focusChange) {
                            AudioManager.AUDIOFOCUS_GAIN -> {
                                android.util.Log.d(TAG, "获得音频焦点")
                                exoPlayer?.volume = 1.0f
                            }
                            AudioManager.AUDIOFOCUS_LOSS_TRANSIENT_CAN_DUCK -> {
                                android.util.Log.d(TAG, "音频焦点暂时丢失（可降低音量）")
                                // 不降低音量，保持对讲清晰
                            }
                            AudioManager.AUDIOFOCUS_LOSS_TRANSIENT -> {
                                android.util.Log.d(TAG, "音频焦点暂时丢失")
                                // 不暂停播放，继续对讲
                            }
                            AudioManager.AUDIOFOCUS_LOSS -> {
                                android.util.Log.d(TAG, "音频焦点永久丢失")
                                // 停止播放
                                stopPlaying()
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
                    AudioManager.AUDIOFOCUS_GAIN_TRANSIENT_MAY_DUCK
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
     * 开始播放音频流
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
            
            // 请求音频焦点（使用 MAY_DUCK 模式，不会打断推流）
            if (!requestAudioFocus()) {
                android.util.Log.w(TAG, "⚠️ 音频焦点请求失败，但继续播放")
            }
            
            // 设置音量为最大
            exoPlayer?.volume = 1.0f
            android.util.Log.d(TAG, "音量设置为: 1.0")
            
            // 创建 MediaItem
            val mediaItem = MediaItem.fromUri(url)
            
            // 根据 URL 类型创建不同的 MediaSource
            val mediaSource = when {
                url.startsWith("rtsp://") -> {
                    android.util.Log.d(TAG, "使用 RTSP MediaSource")
                    RtspMediaSource.Factory()
                        .setTimeoutMs(15000)  // 增加超时时间
                        .createMediaSource(mediaItem)
                }
                url.startsWith("rtmp://") || url.contains(".flv") -> {
                    android.util.Log.d(TAG, "使用 Progressive MediaSource (RTMP/FLV)")
                    // ExoPlayer 需要 RTMP 扩展库，这里使用 HTTP 数据源
                    val dataSourceFactory = DefaultHttpDataSource.Factory()
                        .setUserAgent("ExoPlayer-AudioPlayer/1.0")
                        .setConnectTimeoutMs(15000)  // 增加连接超时
                        .setReadTimeoutMs(15000)     // 增加读取超时
                        .setAllowCrossProtocolRedirects(true)
                    
                    ProgressiveMediaSource.Factory(dataSourceFactory)
                        .createMediaSource(mediaItem)
                }
                else -> {
                    android.util.Log.d(TAG, "使用默认 MediaSource")
                    val dataSourceFactory = DefaultHttpDataSource.Factory()
                        .setUserAgent("ExoPlayer-AudioPlayer/1.0")
                        .setConnectTimeoutMs(15000)
                        .setReadTimeoutMs(15000)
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
            
            android.util.Log.d(TAG, "✅ 播放器已启动，等待缓冲...")
            true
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
