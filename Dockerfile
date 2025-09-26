# Multi-stage Dockerfile for whisper.cpp
FROM ubuntu:22.04 as base

# Set non-interactive frontend for apt
ENV DEBIAN_FRONTEND=noninteractive

# Install basic dependencies
RUN apt-get update && apt-get install -y \
    build-essential \
    cmake \
    curl \
    git \
    libfftw3-dev \
    libopenblas-dev \
    pkg-config \
    python3 \
    python3-pip \
    wget \
    && rm -rf /var/lib/apt/lists/*

# Install FFmpeg for audio format support
RUN apt-get update && apt-get install -y \
    libavcodec-dev \
    libavformat-dev \
    libavutil-dev \
    libswresample-dev \
    ffmpeg \
    && rm -rf /var/lib/apt/lists/*

# Set working directory
WORKDIR /app

# Copy source code
COPY . .

# Build whisper.cpp
RUN cmake -B build \
    -DWHISPER_BUILD_EXAMPLES=ON \
    -DWHISPER_BUILD_TESTS=OFF \
    -DWHISPER_FFMPEG=ON \
    -DGGML_BLAS=ON \
    -DCMAKE_BUILD_TYPE=Release

RUN cmake --build build -j --config Release

# Download default model (tiny for fast performance)
RUN ./models/download-ggml-model.sh tiny

# Create directories for uploads and results
RUN mkdir -p /tmp/uploads /tmp/results

# Create non-root user
RUN useradd -m -u 1000 whisper && \
    chown -R whisper:whisper /app /tmp/uploads /tmp/results
USER whisper

# Expose port
EXPOSE 8080

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
    CMD curl -f http://localhost:8080/health || exit 1

# Set environment variables
ENV WHISPER_MODEL_PATH=/app/models/ggml-base.en.bin
ENV WHISPER_THREADS=4
ENV WHISPER_LANGUAGE=en
ENV API_PORT=8080
ENV API_HOST=0.0.0.0
ENV ENABLE_FFMPEG=true

# Default command
CMD ./build/bin/whisper-server \
     --model "${WHISPER_MODEL_PATH}" \
     --host "${API_HOST}" \
     --port "${API_PORT}" \
     --threads "${WHISPER_THREADS}" \
     --language "${WHISPER_LANGUAGE}" \
     --convert