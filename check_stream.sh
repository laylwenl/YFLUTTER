#!/bin/bash

# 检查RTMP推流状态
echo "========== 检查RTMP推流状态 =========="
echo ""

STREAM_ID="6401060013100800001M_6401060013100800001M"
SERVER="192.168.2.14:8016"

echo "流ID: $STREAM_ID"
echo "服务器: $SERVER"
echo ""

# 查询流信息
echo "查询流信息..."
curl -s "http://$SERVER/index/api/getMediaList?app=rtp&stream=$STREAM_ID" | python3 -m json.tool

echo ""
echo "=========================================="
