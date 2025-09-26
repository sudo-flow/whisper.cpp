# Whisper.cpp Docker Setup

This document provides instructions for running whisper.cpp in Docker with support for API calls, streaming, and batch requests.

## Quick Start

### Prerequisites
- Docker and Docker Compose installed
- At least 4GB of RAM available for the container
- Sufficient disk space for models (~1-4GB depending on model)

### 1. Clone and Setup
```bash
git clone https://github.com/ggml-org/whisper.cpp.git
cd whisper.cpp
```

### 2. Configure Environment
```bash
# Copy environment template
cp .env.example .env

# Edit configuration if needed
nano .env
```

### 3. Start the Service
```bash
# Build and start the container
docker-compose up -d

# View logs
docker-compose logs -f
```

The API will be available at `http://localhost:8080`

## Configuration

### Environment Variables

Key configuration options in `.env` (unified configuration for both services):

| Variable | Default | Description |
|----------|---------|-------------|
| `WHISPER_MODEL_PATH` | `/models/ggml-tiny.bin` | Path to Whisper model (shared) |
| `WHISPER_LANGUAGE` | `en` | Language code (shared) |
| `API_PORT` | `8080` | Port for the API server |
| `API_THREADS` | `4` | Number of CPU threads for API service |
| `API_TRANSLATE` | `false` | Translate to English (API service) |
| `API_WORD_TIMESTAMPS` | `true` | Include word-level timestamps (API service) |
| `ENABLE_FFMPEG` | `true` | Enable audio format conversion (API service) |
| `API_MEMORY_LIMIT` | `4G` | Memory limit for API container |
| `STREAM_MEMORY_LIMIT` | `2G` | Memory limit for streaming container |
| `STREAM_THREADS` | `2` | Number of CPU threads for streaming |
| `STREAM_CAPTURE_ID` | `-1` | Audio capture device ID for streaming |
| `STREAM_VAD_ENABLED` | `false` | Enable Voice Activity Detection (streaming) |

### Model Selection

The Dockerfile downloads the `base.en` model by default. To use a different model:

1. **Before building**: Modify the Dockerfile to download your preferred model:
   ```dockerfile
   RUN ./models/download-ggml-model.sh tiny        # 75MB, fast
   RUN ./models/download-ggml-model.sh base        # 142MB, balanced
   RUN ./models/download-ggml-model.sh small       # 466MB, accurate
   RUN ./models/download-ggml-model.sh medium      # 1.5GB, very accurate
   RUN ./models/download-ggml-model.sh large-v3-turbo  # 1.5GB, best performance/accuracy
   ```

2. **After building**: Mount different models:
   ```bash
   # Mount specific model directory
   docker run -v ./models:/models:ro whisper-api
   ```

## API Usage

### Health Check
```bash
curl http://localhost:8080/health
```

### Basic Transcription (File Upload)
```bash
curl -X POST http://localhost:8080/inference \
  -H "Content-Type: multipart/form-data" \
  -F "file=@/path/to/audio.wav" \
  -F "language=en" \
  -F "response_format=json"
```

### Transcription with Parameters
```bash
curl -X POST http://localhost:8080/inference \
  -H "Content-Type: multipart/form-data" \
  -F "file=@/path/to/audio.mp3" \
  -F "temperature=0.0" \
  -F "beam_size=5" \
  -F "word_timestamps=true" \
  -F "translate=false" \
  -F "response_format=json"
```

### Load Different Model
```bash
curl -X POST http://localhost:8080/load \
  -H "Content-Type: multipart/form-data" \
  -F "model=/models/ggml-tiny.bin"
```

### Streaming Audio (Real-time)
For streaming audio, you can send audio chunks:

```bash
# Send audio data in chunks
curl -X POST http://localhost:8080/stream \
  -H "Content-Type: application/octet-stream" \
  --data-binary @/path/to/audio.raw
```

### Batch Processing
To process multiple files:

```bash
# Process multiple files in one request
curl -X POST http://localhost:8080/batch \
  -H "Content-Type: multipart/form-data" \
  -F "files=@file1.wav" \
  -F "files=@file2.mp3" \
  -F "files=@file3.m4a" \
  -F "language=en"
```

## Audio Format Support

### Supported Formats
- **WAV** - Native format (16kHz, 16-bit, mono)
- **MP3** - Requires FFmpeg (enabled by default)
- **M4A** - Requires FFmpeg
- **FLAC** - Requires FFmpeg
- **OGG** - Requires FFmpeg

### Format Conversion
The API automatically converts audio to the required format:

```bash
# The API handles conversion automatically
curl -X POST http://localhost:8080/inference \
  -F "file=@audio.mp3"  # Will be converted to WAV
```

## Resource Management

### Memory Requirements
- **tiny**: ~273 MB RAM
- **base**: ~388 MB RAM
- **small**: ~852 MB RAM
- **medium**: ~2.1 GB RAM
- **large-v3-turbo**: ~2.1 GB RAM

### CPU Optimization
- **BLAS Support**: Enabled by default for CPU acceleration
- **Thread Configuration**: Adjust `WHISPER_THREADS` based on available cores
- **Memory Limits**: Set via `MEMORY_LIMIT` environment variable

## Advanced Features

### Voice Activity Detection (VAD)
Enable VAD to process only speech segments:

1. Download VAD model:
   ```bash
   ./models/download-vad-model.sh silero-v5.1.2
   ```

2. Enable in configuration:
   ```env
   ENABLE_VAD=true
   VAD_MODEL_PATH=/models/ggml-silero-v5.1.2.bin
   VAD_THRESHOLD=0.5
   ```

3. Use in API calls:
   ```bash
   curl -X POST http://localhost:8080/inference \
     -F "file=@audio.wav" \
     -F "vad=true" \
     -F "vad_threshold=0.5"
   ```

### Word-level Timestamps
Get precise timing for each word:

```bash
curl -X POST http://localhost:8080/inference \
  -F "file=@audio.wav" \
  -F "word_timestamps=true"
```

### Translation
Translate from any language to English:

```bash
curl -X POST http://localhost:8080/inference \
  -F "file=@audio.wav" \
  -F "translate=true" \
  -F "language=auto"  # Auto-detect source language
```

## Monitoring and Logs

### View Logs
```bash
# View all logs
docker-compose logs

# Follow logs in real-time
docker-compose logs -f

# View service-specific logs
docker-compose logs whisper-api
```

### Performance Monitoring
```bash
# View container resource usage
docker stats

# Container health status
docker ps
```

### Health Check Endpoint
```bash
curl http://localhost:8080/health
```

## Troubleshooting

### Common Issues

**Out of Memory**
- Reduce `MEMORY_LIMIT` in `.env`
- Use a smaller model (tiny or base)
- Reduce `WHISPER_THREADS`

**Slow Performance**
- Increase `WHISPER_THREADS` (but don't exceed CPU cores)
- Use a smaller model for faster processing
- Enable VAD to process less audio

**Audio Format Issues**
- Ensure FFmpeg is enabled (`ENABLE_FFMPEG=true`)
- Check audio file integrity
- Try converting to WAV manually first

**Model Loading Issues**
- Verify model file exists in mounted volume
- Check model file permissions
- Ensure sufficient disk space

### Debug Mode
Enable debug logging:

```bash
# Add debug flag to command
docker-compose run --rm whisper-api \
  --debug-mode \
  --print-progress
```

## Development

### Building the Image
```bash
# Build the Docker image
docker-compose build

# Force rebuild
docker-compose build --no-cache
```

### Running Custom Commands
```bash
# Access container shell
docker-compose exec whisper-api bash

# Run custom whisper command
docker-compose exec whisper-api \
  ./build/bin/whisper-cli \
  --model /models/ggml-base.en.bin \
  --file /samples/jfk.wav
```

### Testing the API
```bash
# Test with sample audio
curl -X POST http://localhost:8080/inference \
  -F "file=@samples/jfk.wav" \
  -F "language=en"
```

## Security Notes

- The service runs as non-root user (`whisper`)
- File uploads are stored in `/tmp/uploads` with proper permissions
- Consider adding authentication for production use
- Use HTTPS in production (add SSL termination)
- Validate and sanitize file uploads
- Set appropriate resource limits to prevent abuse

## Production Deployment

For production deployment, consider:

1. **SSL/TLS**: Add SSL termination
2. **Authentication**: Implement API key or OAuth
3. **Rate Limiting**: Add rate limiting
4. **Monitoring**: Add comprehensive logging and monitoring
5. **Scaling**: Use multiple instances with load balancer
6. **Persistence**: Use persistent storage for models and results

Example production docker-compose override:

```yaml
services:
  whisper-api:
    environment:
      - ENABLE_AUTH=true
      - API_KEY=${API_KEY}
    volumes:
      - ./ssl:/etc/ssl:ro
    ports:
      - "443:8443"
    deploy:
      replicas: 3
      resources:
        limits:
          memory: 4G
          cpus: '2.0'
```