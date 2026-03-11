#!/bin/bash

# RTMP 音频诊断脚本
# 用于测试 RTMP 推流的音频是否正常

echo "=========================================="
echo "RTMP 音频诊断工具"
echo "=========================================="
echo ""

# RTMP 地址
RTMP_URL="rtmp://192.168.2.14:1935/rtp/6401060013100800001M_6401060013100800001M"

echo "测试地址: $RTMP_URL"
echo ""

# 检查 ffmpeg 和 ffplay 是否安装
if ! command -v ffprobe &> /dev/null; then
    echo "❌ 错误: 未找到 ffprobe"
    echo "请安装 ffmpeg: brew install ffmpeg"
    exit 1
fi

if ! command -v ffplay &> /dev/null; then
    echo "❌ 错误: 未找到 ffplay"
    echo "请安装 ffmpeg: brew install ffmpeg"
    exit 1
fi

echo "✅ ffmpeg 工具已安装"
echo ""

# 步骤 1: 检查流信息
echo "=========================================="
echo "步骤 1: 检查 RTMP 流信息"
echo "=========================================="
echo ""

ffprobe -v error -show_entries stream=codec_type,codec_name,sample_rate,channels,bit_rate -of default=noprint_wrappers=1 "$RTMP_URL" 2>&1

echo ""
echo "请检查上面的输出："
echo "1. 是否有 codec_type=audio 这一行？"
echo "2. 音频编码是什么？(应该是 aac)"
echo "3. 采样率是多少？(应该是 32000 或 44100)"
echo ""

read -p "按回车键继续播放测试..."

# 步骤 2: 播放测试
echo ""
echo "=========================================="
echo "步骤 2: 播放 RTMP 流"
echo "=========================================="
echo ""
echo "即将打开播放器..."
echo ""
echo "测试说明："
echo "1. 确保手机正在推流（调度中心已发送推流指令）"
echo "2. 在手机上对着麦克风说话"
echo "3. 检查是否能听到声音"
echo "4. 如果听不到声音，按键盘上的 'A' 键切换音频轨道"
echo "5. 按 'Q' 键退出播放器"
echo ""

read -p "准备好了吗？按回车键开始播放..."

ffplay -analyzeduration 1000000 -probesize 1000000 -volume 100 "$RTMP_URL"

echo ""
echo "=========================================="
echo "测试完成"
echo "=========================================="
echo ""
echo "请回答以下问题："
echo "1. 能看到视频画面吗？ (是/否)"
echo "2. 能听到音频吗？ (是/否)"
echo "3. 如果听不到，按 'A' 键后能听到吗？ (是/否)"
echo ""
echo "根据测试结果："
echo "- 如果能听到声音：问题在调度中心的播放器配置"
echo "- 如果听不到声音：问题在 RTMP 服务器或音频编码"
echo ""
