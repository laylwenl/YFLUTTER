package com.nxjwxx.food_app

import android.content.Context
import android.media.AudioManager

/**
 * 音频模式管理器
 * 用于在对讲时配置正确的音频模式，启用系统级回声消除（AEC）
 */
class AudioModeManager(private val context: Context) {
    
    private var audioManager: AudioManager? = null
    private var originalMode: Int = AudioManager.MODE_NORMAL
    private var originalSpeakerphoneState: Boolean = false
    
    companion object {
        private const val TAG = "AudioModeManager"
    }
    
    init {
        audioManager = context.getSystemService(Context.AUDIO_SERVICE) as AudioManager
    }
    
    /**
     * 启用对讲模式
     * - 设置为通信模式（MODE_IN_COMMUNICATION）
     * - 启用扬声器
     * - 系统会自动启用 AEC（回声消除）、AGC（自动增益）、NS（噪声抑制）
     */
    fun enableIntercomMode() {
        try {
            android.util.Log.d(TAG, "========== 启用对讲模式 ==========")
            
            // 保存当前状态
            originalMode = audioManager?.mode ?: AudioManager.MODE_NORMAL
            originalSpeakerphoneState = audioManager?.isSpeakerphoneOn ?: false
            
            android.util.Log.d(TAG, "原始音频模式: $originalMode")
            android.util.Log.d(TAG, "原始扬声器状态: $originalSpeakerphoneState")
            
            // 设置为通信模式（关键！会启用系统级 AEC）
            audioManager?.mode = AudioManager.MODE_IN_COMMUNICATION
            
            // 启用扬声器（免提模式）
            audioManager?.isSpeakerphoneOn = true
            
            android.util.Log.d(TAG, "✅ 对讲模式已启用")
            android.util.Log.d(TAG, "   - 音频模式: MODE_IN_COMMUNICATION")
            android.util.Log.d(TAG, "   - 扬声器: 已启用")
            android.util.Log.d(TAG, "   - 系统 AEC: 自动启用")
        } catch (e: Exception) {
            android.util.Log.e(TAG, "❌ 启用对讲模式失败: ${e.message}", e)
        }
    }
    
    /**
     * 禁用对讲模式，恢复原始音频设置
     */
    fun disableIntercomMode() {
        try {
            android.util.Log.d(TAG, "========== 禁用对讲模式 ==========")
            
            // 恢复原始音频模式
            audioManager?.mode = originalMode
            audioManager?.isSpeakerphoneOn = originalSpeakerphoneState
            
            android.util.Log.d(TAG, "✅ 音频模式已恢复")
            android.util.Log.d(TAG, "   - 音频模式: $originalMode")
            android.util.Log.d(TAG, "   - 扬声器: $originalSpeakerphoneState")
        } catch (e: Exception) {
            android.util.Log.e(TAG, "❌ 恢复音频模式失败: ${e.message}", e)
        }
    }
    
    /**
     * 获取当前音频模式
     */
    fun getCurrentMode(): Int {
        return audioManager?.mode ?: AudioManager.MODE_NORMAL
    }
    
    /**
     * 检查是否在对讲模式
     */
    fun isInIntercomMode(): Boolean {
        return audioManager?.mode == AudioManager.MODE_IN_COMMUNICATION
    }
}
