package com.nxjwxx.cloud_coding_archiving

import android.app.Application
import android.util.Log
import java.lang.reflect.Field

/**
 * 自定义Application
 * 用于全局配置
 */
class MyApplication : Application() {
    override fun onCreate() {
        super.onCreate()
        
        // 禁用RtmpSender的日志输出
        disableRtmpSenderLogs()
    }
    
    /**
     * 禁用RtmpSender的日志输出
     * 通过反射修改RtmpSender的日志开关
     */
    private fun disableRtmpSenderLogs() {
        try {
            // 尝试获取RtmpSender类
            val rtmpSenderClass = Class.forName("com.pedro.rtmp.rtmp.RtmpSender")
            
            // 查找日志开关字段（可能的字段名）
            val possibleFieldNames = listOf("TAG", "DEBUG", "VERBOSE", "enableLogs")
            
            for (fieldName in possibleFieldNames) {
                try {
                    val field: Field = rtmpSenderClass.getDeclaredField(fieldName)
                    field.isAccessible = true
                    
                    // 如果是boolean类型，设置为false
                    if (field.type == Boolean::class.javaPrimitiveType) {
                        field.setBoolean(null, false)
                        Log.d("MyApplication", "成功禁用RtmpSender日志: $fieldName")
                    }
                } catch (e: NoSuchFieldException) {
                    // 字段不存在，继续尝试下一个
                }
            }
        } catch (e: Exception) {
            Log.w("MyApplication", "无法禁用RtmpSender日志: ${e.message}")
        }
    }
}
