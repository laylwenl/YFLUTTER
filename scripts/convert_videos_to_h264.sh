#!/bin/bash

# 批量将 HEVC (H.265) 视频转换为 H.264
# 使用方法: ./convert_videos_to_h264.sh /path/to/videos

set -e

# 检查参数
if [ $# -eq 0 ]; then
    echo "使用方法: $0 <视频目录>"
    echo "示例: $0 /path/to/videos"
    exit 1
fi

VIDEO_DIR="$1"
OUTPUT_DIR="${VIDEO_DIR}/h264_converted"

# 检查 ffmpeg 是否安装
if ! command -v ffmpeg &> /dev/null; then
    echo "错误: 未找到 ffmpeg"
    echo "请先安装 ffmpeg:"
    echo "  macOS: brew install ffmpeg"
    echo "  Ubuntu: sudo apt-get install ffmpeg"
    echo "  CentOS: sudo yum install ffmpeg"
    exit 1
fi

# 创建输出目录
mkdir -p "$OUTPUT_DIR"

echo "========================================="
echo "视频转码工具 - HEVC 转 H.264"
echo "========================================="
echo "输入目录: $VIDEO_DIR"
echo "输出目录: $OUTPUT_DIR"
echo ""

# 统计视频文件
total_files=$(find "$VIDEO_DIR" -maxdepth 1 -type f \( -iname "*.mp4" -o -iname "*.mov" -o -iname "*.avi" -o -iname "*.mkv" \) | wc -l)
echo "找到 $total_files 个视频文件"
echo ""

if [ "$total_files" -eq 0 ]; then
    echo "未找到视频文件"
    exit 0
fi

# 转换计数器
converted=0
skipped=0
failed=0

# 遍历视频文件
find "$VIDEO_DIR" -maxdepth 1 -type f \( -iname "*.mp4" -o -iname "*.mov" -o -iname "*.avi" -o -iname "*.mkv" \) | while read -r video_file; do
    filename=$(basename "$video_file")
    name="${filename%.*}"
    ext="${filename##*.}"
    output_file="$OUTPUT_DIR/${name}_h264.mp4"
    
    echo "----------------------------------------"
    echo "处理: $filename"
    
    # 检查是否已经是 H.264
    codec=$(ffprobe -v error -select_streams v:0 -show_entries stream=codec_name -of default=noprint_wrappers=1:nokey=1 "$video_file" 2>/dev/null)
    
    if [ "$codec" = "h264" ]; then
        echo "  ✓ 已经是 H.264 格式，跳过"
        ((skipped++))
        continue
    fi
    
    echo "  当前编码: $codec"
    echo "  转换为: H.264"
    
    # 转换视频
    # -c:v libx264: 使用 H.264 编码器
    # -crf 23: 质量控制 (18-28，越小质量越好，23 是推荐值)
    # -preset medium: 编码速度 (ultrafast, superfast, veryfast, faster, fast, medium, slow, slower, veryslow)
    # -c:a copy: 音频直接复制，不重新编码
    # -movflags +faststart: 优化网络播放
    if ffmpeg -i "$video_file" \
        -c:v libx264 \
        -crf 23 \
        -preset medium \
        -c:a copy \
        -movflags +faststart \
        -y \
        "$output_file" 2>&1 | grep -E "time=|error"; then
        
        # 获取文件大小
        original_size=$(du -h "$video_file" | cut -f1)
        converted_size=$(du -h "$output_file" | cut -f1)
        
        echo "  ✓ 转换成功"
        echo "  原始大小: $original_size"
        echo "  转换后: $converted_size"
        ((converted++))
    else
        echo "  ✗ 转换失败"
        ((failed++))
    fi
done

echo ""
echo "========================================="
echo "转换完成"
echo "========================================="
echo "总计: $total_files 个文件"
echo "转换: $converted 个"
echo "跳过: $skipped 个 (已是 H.264)"
echo "失败: $failed 个"
echo ""
echo "转换后的文件保存在: $OUTPUT_DIR"
