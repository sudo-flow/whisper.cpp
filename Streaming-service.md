# Whisper.cpp Streaming Service

This document provides instructions for running whisper.cpp streaming service in Docker for real-time audio transcription.

## Quick Start

### Prerequisites
- Docker and Docker Compose installed
- Audio device access (for microphone input)
- At least 2GB of RAM available for the container
- Sufficient disk space for models (~75MB for tiny model)

### 1. Start the Streaming Service

```bash
# Build and start the streaming container
docker compose -f docker-compose.stream.yml up -d

# View logs in real-time
docker compose -f docker-compose.stream.yml logs -f
```

### 2. Test Audio Input

The streaming service will automatically start listening for audio input from the default microphone. Transcription results will appear in the logs.

## Architecture Overview

### Components

**Streaming Service (`whisper-stream`)**
- Real-time microphone audio capture using SDL2
- Live speech-to-text transcription
- Voice Activity Detection (VAD) support
- Configurable audio processing parameters

**Audio Pipeline**
1. **Audio Capture**: SDL2 captures audio from microphone
2. **Preprocessing**: Audio is converted to 16kHz mono format
3. **Chunking**: Audio is processed in configurable chunks (default: 3000ms)
4. **Transcription**: Whisper model transcribes each chunk
5. **Output**: Results are printed to console/logs

### Key Differences from API Service

| Feature | API Service | Streaming Service |
|---------|------------|-------------------|
| **Input Method** | File upload via HTTP | Real-time microphone capture |
| **Processing** | Batch processing | Real-time streaming |
| **Latency** | Higher (full file) | Lower (chunked) |
| **Use Case** | Pre-recorded audio | Live transcription |
| **Interface** | HTTP REST API | Console output |

## Configuration

### Environment Variables (.env)

The streaming service uses the unified `.env` configuration file. Key streaming variables:

| Variable | Default | Description |
|----------|---------|-------------|
| `WHISPER_MODEL_PATH` | `/models/ggml-tiny.bin` | Path to Whisper model (shared) |
| `WHISPER_LANGUAGE` | `en` | Language code (shared) |
| `STREAM_THREADS` | `2` | Number of CPU threads for streaming |
| `STREAM_CAPTURE_ID` | `-1` | Audio capture device ID (-1 for default) |
| `STREAM_VAD_ENABLED` | `false` | Enable Voice Activity Detection |
| `STREAM_VAD_THRESHOLD` | `0.5` | VAD threshold (0.0-1.0) |
| `STREAM_SAVE_AUDIO` | `false` | Save recorded audio to file |
| `STREAM_MEMORY_LIMIT` | `2G` | Memory limit for streaming container |
| `STREAM_CPU_LIMIT` | `1.0` | CPU limit for streaming container |

### Audio Device Configuration

#### List Available Audio Devices
```bash
# Access container shell
docker compose -f docker-compose.stream.yml exec whisper-stream bash

# List audio devices
./build/bin/whisper-stream --help
# Look for device information in the output
```

#### Configure Specific Device
```bash
# Edit .env
STREAM_CAPTURE_ID=0  # Use specific device ID
```

### Voice Activity Detection (VAD)

Enable VAD to process only speech segments:

1. **Enable VAD in configuration**:
   ```env
   STREAM_VAD_ENABLED=true
   STREAM_VAD_THRESHOLD=0.5
   ```

2. **Restart the service**:
   ```bash
   docker compose -f docker-compose.stream.yml restart
   ```

3. **Adjust threshold**:
   - Lower values (0.1-0.3): More sensitive, may catch background noise
   - Higher values (0.6-0.8): Less sensitive, may miss quiet speech
   - Default (0.5): Balanced sensitivity

## Usage Examples

### Basic Real-time Transcription
```bash
# Start with default settings
docker compose -f docker-compose.stream.yml up -d

# Watch live transcription
docker compose -f docker-compose.stream.yml logs -f
```

### Transcription with VAD
```bash
# Enable VAD for better accuracy
echo "STREAM_VAD_ENABLED=true" >> .env.stream
echo "STREAM_VAD_THRESHOLD=0.6" >> .env.stream

# Restart service
docker compose -f docker-compose.stream.yml restart
```

### Save Audio Recordings
```bash
# Enable audio saving
echo "STREAM_SAVE_AUDIO=true" >> .env.stream

# Restart service
docker compose -f docker-compose.stream.yml restart

# Audio files will be saved to mounted volume
docker volume ls | grep whisper-stream-audio
```

### Different Language Support
```bash
# Configure for Spanish transcription
echo "WHISPER_LANGUAGE=es" >> .env.stream

# Restart service
docker compose -f docker-compose.stream.yml restart
```

## Performance Optimization

### Model Selection

Choose the right model based on your needs:

| Model | Size | RAM | Speed | Accuracy | Best For |
|-------|------|-----|-------|----------|----------|
| `tiny` | 75MB | 273MB | Fastest | Good | Quick transcription, testing |
| `base` | 142MB | 388MB | Fast | Better | General use |
| `small` | 466MB | 852MB | Medium | Good | Better accuracy |
| `medium` | 1.5GB | 2.1GB | Slow | Very Good | High accuracy |

### Resource Allocation

#### Memory Requirements
- **tiny**: ~500MB total container memory
- **base**: ~750MB total container memory
- **small**: ~1.2GB total container memory
- **medium**: ~2.5GB total container memory

#### CPU Optimization
```yaml
# In docker-compose.stream.yml
deploy:
  resources:
    limits:
      memory: 1G    # Adjust based on model
      cpus: '1.0'   # Number of CPU cores
    reservations:
      memory: 512M
      cpus: '0.5'
```

### Audio Quality Tips

1. **Use a good microphone** - USB microphones generally work better
2. **Reduce background noise** - Quiet environment improves accuracy
3. **Speak clearly** - Clear pronunciation at moderate volume
4. **Optimal distance** - 6-12 inches from microphone
5. **Avoid audio clipping** - Don't speak too loudly

## Troubleshooting

### Common Issues

**No Audio Devices Found**
```bash
# Check if audio devices are accessible
docker compose -f docker-compose.stream.yml exec whisper-stream arecord -l

# If no devices, ensure host has audio devices available
arecord -l
```

**Permission Denied for Audio Devices**
```bash
# Add user to audio group on host
sudo usermod -a -G audio $USER

# Restart Docker service
sudo systemctl restart docker
```

**Poor Transcription Quality**
- Reduce background noise
- Ensure microphone is working properly
- Try a larger model for better accuracy
- Enable VAD to filter silence
- Adjust microphone input levels

**High Latency**
- Use smaller model (tiny or base)
- Reduce thread count if CPU is overloaded
- Enable VAD to reduce processing
- Check system resource usage

**Container Won't Start**
```bash
# Check for errors
docker compose -f docker-compose.stream.yml logs

# Ensure no other containers are using audio devices
docker ps
```

### Debug Mode

Enable verbose logging:
```bash
# Access container shell
docker compose -f docker-compose.stream.yml exec whisper-stream bash

# Run with verbose output
./build/bin/whisper-stream --model /models/ggml-tiny.bin --verbose
```

### Audio Device Testing

Test microphone outside container:
```bash
# Test microphone on host
arecord -d 5 -f cd test.wav
aplay test.wav

# Test inside container
docker compose -f docker-compose.stream.yml exec whisper-stream bash
arecord -d 5 -f cd /tmp/test.wav
aplay /tmp/test.wav
```

## Advanced Features

### Multiple Language Support

The streaming service can transcribe multiple languages:

```bash
# Auto-detect language
WHISPER_LANGUAGE=auto

# Specific languages
WHISPER_LANGUAGE=en  # English
WHISPER_LANGUAGE=es  # Spanish
WHISPER_LANGUAGE=fr  # French
WHISPER_LANGUAGE=de  # German
WHISPER_LANGUAGE=zh  # Chinese
```

### Translation to English

Enable real-time translation:
```bash
# Add translation flag to Dockerfile CMD
--translate true
```

### Custom Audio Parameters

Adjust audio processing parameters:
```bash
# Audio chunk size (milliseconds)
--step 3000

# Audio length per chunk (milliseconds)
--length 10000

# Audio to keep between chunks (milliseconds)
--keep 200

# Maximum tokens per chunk
--max-tokens 32
```

## Monitoring and Logs

### View Logs
```bash
# All logs
docker compose -f docker-compose.stream.yml logs

# Follow logs in real-time
docker compose -f docker-compose.stream.yml logs -f

# Service-specific logs
docker compose -f docker-compose.stream.yml logs whisper-stream
```

### Performance Monitoring
```bash
# Container resource usage
docker stats

# Container health status
docker ps | grep whisper-stream

# Audio device usage
docker compose -f docker-compose.stream.yml exec whisper-stream cat /proc/asound/pcm
```

### Log Analysis
Look for these patterns in logs:
- `[timestamp] >` - Transcription result
- `VAD` - Voice activity detection events
- `Processing` - Audio processing status
- `ERROR` - Error messages

## Security Considerations

- The service runs as non-root user (`whisper`)
- Audio device access requires privileged mode
- Consider network isolation for production
- Audio data is processed locally, not sent externally
- File permissions are properly set on volumes

## Production Deployment

For production deployment, consider:

1. **Resource Management**: Set appropriate memory and CPU limits
2. **Monitoring**: Add comprehensive logging and monitoring
3. **Security**: Isolate network access and secure audio devices
4. **Backup**: Regular backup of configuration and audio files
5. **Scaling**: Use multiple instances for high availability

Example production configuration:
```yaml
deploy:
  replicas: 1
  resources:
    limits:
      memory: 2G
      cpus: '2.0'
    reservations:
      memory: 1G
      cpus: '1.0'
  restart_policy:
    condition: on-failure
    delay: 5s
    max_attempts: 3
    window: 120s
```

## Integration Examples

### Combine with API Service

Run both services simultaneously:
```bash
# Start API service
docker compose up -d

# Start streaming service
docker compose -f docker-compose.stream.yml up -d

# Both services can use the same models
```

### Use with External Applications

The streaming service outputs to console, which can be:

1. **Piped to other applications**:
   ```bash
   docker compose -f docker-compose.stream.yml logs -f | grep ">" | cut -d'>' -f2
   ```

2. **Saved to file**:
   ```bash
   docker compose -f docker-compose.stream.yml logs -f > transcription.log
   ```

3. **Processed by scripts**:
   ```bash
   docker compose -f docker-compose.stream.yml logs -f | python process_transcription.py
   ```

## Support

For issues and questions:
- Check container logs: `docker compose -f docker-compose.stream.yml logs`
- Test audio devices: `arecord -l`
- Verify model files: `ls -la models/`
- Check system resources: `docker stats`