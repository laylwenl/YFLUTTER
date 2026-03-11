#!/bin/bash

# RTMP推流测试脚本

echo "========================================="
echo "RTMP推流测试脚本"
echo "========================================="
echo ""

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# 配置
SERVER_IP="192.168.2.14"
RTMP_PORT="1935"
HTTP_PORT="8080"
STREAM_ID="test_stream"

echo "1. 检查网络连通性..."
if ping -c 1 $SERVER_IP > /dev/null 2>&1; then
    echo -e "${GREEN}✓${NC} 服务器 $SERVER_IP 可达"
else
    echo -e "${RED}✗${NC} 服务器 $SERVER_IP 不可达"
    exit 1
fi

echo ""
echo "2. 检查RTMP端口..."
if nc -z -w 2 $SERVER_IP $RTMP_PORT 2>/dev/null; then
    echo -e "${GREEN}✓${NC} RTMP端口 $RTMP_PORT 开放"
else
    echo -e "${RED}✗${NC} RTMP端口 $RTMP_PORT 未开放"
    exit 1
fi

echo ""
echo "3. 检查HTTP端口..."
if nc -z -w 2 $SERVER_IP $HTTP_PORT 2>/dev/null; then
    echo -e "${GREEN}✓${NC} HTTP端口 $HTTP_PORT 开放"
else
    echo -e "${YELLOW}⚠${NC} HTTP端口 $HTTP_PORT 未开放（WebSocket可能不可用）"
fi

echo ""
echo "4. 测试RTMP推流地址..."
RTMP_URL="rtmp://$SERVER_IP:$RTMP_PORT/rtp/$STREAM_ID"
echo "   推流地址: $RTMP_URL"

# 检查是否安装了ffmpeg
if command -v ffmpeg &> /dev/null; then
    echo ""
    echo "5. 使用FFmpeg测试推流（可选）..."
    echo "   如果你有测试视频文件，可以运行："
    echo "   ffmpeg -re -i test.mp4 -c copy -f flv $RTMP_URL"
else
    echo ""
    echo -e "${YELLOW}⚠${NC} 未安装FFmpeg，跳过推流测试"
    echo "   安装FFmpeg: brew install ffmpeg (macOS)"
fi

echo ""
echo "========================================="
echo "测试完成！"
echo "========================================="
echo ""
echo "推流配置信息："
echo "  服务器IP: $SERVER_IP"
echo "  RTMP端口: $RTMP_PORT"
echo "  推流地址: $RTMP_URL"
echo ""
echo "拉流地址（用于验证）："
echo "  RTMP: rtmp://$SERVER_IP:$RTMP_PORT/rtp/$STREAM_ID"
echo "  HTTP-FLV: http://$SERVER_IP/rtp/$STREAM_ID.flv"
echo "  HLS: http://$SERVER_IP/rtp/$STREAM_ID/hls.m3u8"
echo ""
echo "下一步："
echo "  1. 运行 'flutter run' 启动应用"
echo "  2. 进入实时执法页面"
echo "  3. 在调度中心发送推流指令"
echo "  4. 观察日志输出"
echo ""
