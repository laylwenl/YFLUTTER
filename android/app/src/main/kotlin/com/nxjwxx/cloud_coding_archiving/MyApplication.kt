package com.example.y_flutter

import android.app.Application

/**
 * 自定义 Application
 * 用于全局配置
 */
class MyApplication : Application() {
    override fun onCreate() {
        super.onCreate()
        // 全局初始化配置
    }
}
