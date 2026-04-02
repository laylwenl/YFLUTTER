#!/bin/bash

# YFlutter 文档服务器启动脚本

echo "🚀 启动 YFlutter 文档服务器..."
echo ""

# 检查 Python 是否安装
if command -v python3 &> /dev/null; then
    echo "使用 Python 启动服务器..."
    echo "📖 文档地址: http://localhost:8000/documentation.html"
    echo "按 Ctrl+C 停止服务器"
    echo ""
    cd "$(dirname "$0")"
    python3 -m http.server 8000
elif command -v python &> /dev/null; then
    echo "使用 Python 启动服务器..."
    echo "📖 文档地址: http://localhost:8000/documentation.html"
    echo "按 Ctrl+C 停止服务器"
    echo ""
    cd "$(dirname "$0")"
    python -m http.server 8000
else
    echo "❌ 未找到 Python，请安装 Python 或使用其他方式启动服务器"
    echo ""
    echo "其他启动方式："
    echo "1. 使用 Node.js: npx http-server docs -p 8000"
    echo "2. 直接打开: open docs/documentation.html"
fi
