#!/bin/bash

# 过滤掉RtmpSender的日志，只显示有用的日志
# 使用方法: ./filter_logs.sh

echo "开始过滤日志，排除RtmpSender..."
echo "按Ctrl+C停止"
echo ""

adb logcat | grep -v "RtmpSender" | grep -E "flutter|Controller|RTMP|WebSocket|AudioPlayer|Camera|Error|Exception"
