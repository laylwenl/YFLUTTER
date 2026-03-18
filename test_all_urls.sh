#!/bin/bash

# 测试所有可能的对讲音频流 URL

STREAM_ID="6401060013100800001M_6401060013100800001M"
HOST="192.168.2.14"

echo "=========================================="
echo "测试所有可能的对讲音频流 URL"
echo "=========================================="
echo ""

echo "1. 测试 broadcast app (服务器返回的)"
echo "URL: http://$HOST:8016/broadcast/$STREAM_ID.live.flv"
curl -I "http://$HOST:8016/broadcast/$STREAM_ID.live.flv" 2>&1 | head -1
echo ""

echo "2. 测试 rtp app (手机推流)"
echo "URL: http://$HOST:8016/rtp/$STREAM_ID.live.flv"
curl -I "http://$HOST:8016/rtp/$STREAM_ID.live.flv" 2>&1 | head -1
echo ""

echo "3. 测试 broadcast RTMP"
echo "URL: rtmp://$HOST:1935/broadcast/$STREAM_ID"
ffprobe -v quiet -print_format json -show_streams "rtmp://$HOST:1935/broadcast/$STREAM_ID" 2>&1 | head -1
echo ""

echo "4. 测试 rtp RTMP"
echo "URL: rtmp://$HOST:1935/rtp/$STREAM_ID"
ffprobe -v quiet -print_format json -show_streams "rtmp://$HOST:1935/rtp/$STREAM_ID" 2>&1 | head -1
echo ""

echo "5. 测试可能的回复流 (reply)"
echo "URL: http://$HOST:8016/broadcast/${STREAM_ID}_reply.live.flv"
curl -I "http://$HOST:8016/broadcast/${STREAM_ID}_reply.live.flv" 2>&1 | head -1
echo ""

echo "6. 测试可能的回复流 (talk)"
echo "URL: http://$HOST:8016/broadcast/${STREAM_ID}_talk.live.flv"
curl -I "http://$HOST:8016/broadcast/${STREAM_ID}_talk.live.flv" 2>&1 | head -1
echo ""

echo "=========================================="
echo "测试完成"
echo "=========================================="
