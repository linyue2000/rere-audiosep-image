# 第一阶段：选择 runtime 镜像，体积比 devel 小很多，但比 base 功能全
FROM nvidia/cuda:12.1.0-runtime-ubuntu22.04

# 设置环境变量：
# 1. 保证 Python 输出不被缓存，能实时看到分轨进度
# 2. 告诉音频分离工具模型存放在哪（建议挂载 OSS 或打入镜像）
ENV PYTHONUNBUFFERED=1 \
    DEBIAN_FRONTEND=noninteractive \
    AUDIO_SEPARATOR_MODEL_DIR=/app/models

# 安装系统依赖：FFmpeg 是核心，python3-pip 用来装工具
RUN apt-get update && apt-get install -y \
    python3.10 \
    python3-pip \
    ffmpeg \
    && rm -rf /var/lib/apt/lists/*

# 修正 Python 软链接
RUN ln -s /usr/bin/python3.10 /usr/bin/python

# 安装 audio-separator 及其 GPU 依赖
# 关键点：指定 torch 的 cu121 仓库，确保在 GPU 上跑，而不是降级到 CPU
RUN pip install --no-cache-dir \
    audio-separator[gpu] \
    --extra-index-url https://download.pytorch.org/whl/cu121

# 创建工作目录
WORKDIR /app

