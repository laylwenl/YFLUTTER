package com.nxjwxx.food_app

import android.content.Intent
import android.media.MediaScannerConnection
import android.net.Uri
import android.util.Log
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    companion object {
        private const val TAG = "MainActivity"
        private const val CHANNEL = "com.example.food_app/gallery"
        private const val AUDIO_MODE_CHANNEL = "com.nxjwxx.food_app/audio_mode"
    }
    
    private var audioModeManager: AudioModeManager? = null
    
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        Log.d(TAG, "Configuring Flutter engine...")
        
        // 初始化音频模式管理器
        audioModeManager = AudioModeManager(this)
        
        // 注册音频播放插件（对讲接收）
        val audioPlugin = AudioPlayerPlugin()
        flutterEngine.plugins.add(audioPlugin)
        Log.d(TAG, "✅ Audio player plugin registered")
        
        // 注册音频模式控制通道
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, AUDIO_MODE_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "enableIntercomMode" -> {
                        audioModeManager?.enableIntercomMode()
                        result.success(true)
                    }
                    "disableIntercomMode" -> {
                        audioModeManager?.disableIntercomMode()
                        result.success(true)
                    }
                    "isInIntercomMode" -> {
                        val isInMode = audioModeManager?.isInIntercomMode() ?: false
                        result.success(isInMode)
                    }
                    else -> result.notImplemented()
                }
            }
        
        // 注册 MediaStore 扫描通道
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "scanFile" -> {
                        val path = call.argument<String>("path")
                        if (path != null) {
                            scanFile(path)
                            result.success(true)
                        } else {
                            result.error("INVALID_ARGUMENT", "Path is null", null)
                        }
                    }
                    else -> result.notImplemented()
                }
            }
        
        Log.d(TAG, "Flutter engine configuration complete")
    }
    
    private fun scanFile(path: String) {
        try {
            // 方法1: 使用 MediaScannerConnection
            MediaScannerConnection.scanFile(
                this,
                arrayOf(path),
                null
            ) { _, _ ->
                Log.d(TAG, "MediaStore scan completed for: $path")
            }
            
            // 方法2: 发送广播通知
            val intent = Intent(Intent.ACTION_MEDIA_SCANNER_SCAN_FILE)
            intent.data = Uri.fromFile(java.io.File(path))
            sendBroadcast(intent)
            
            Log.d(TAG, "File scan initiated for: $path")
        } catch (e: Exception) {
            Log.e(TAG, "Error scanning file: ${e.message}")
        }
    }
}
