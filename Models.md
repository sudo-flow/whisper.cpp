# Whisper Models Guide

This guide covers how to download, manage, and use Whisper models with whisper.cpp.

## Available Models

### Model Sizes and Characteristics

| Model | Disk Size | Memory Usage | Language | Description |
|-------|-----------|--------------|----------|-------------|
| **tiny** | 75 MiB | ~273 MB | Multilingual | Fastest inference, good for quick transcription |
| **tiny.en** | 75 MiB | ~273 MB | English-only | Optimized for English, slightly better accuracy than tiny |
| **base** | 142 MiB | ~388 MB | Multilingual | Good balance of speed and accuracy |
| **base.en** | 142 MiB | ~388 MB | English-only | Better English accuracy than base |
| **small** | 466 MiB | ~852 MB | Multilingual | High accuracy, reasonable speed |
| **small.en** | 466 MiB | ~852 MB | English-only | Excellent English accuracy |
| **small.en-tdrz** | 465 MiB | ~852 MB | English-only | Includes speaker diarization support |
| **medium** | 1.5 GiB | ~2.1 GB | Multilingual | Very high accuracy |
| **medium.en** | 1.5 GiB | ~2.1 GB | English-only | Best English accuracy |
| **large-v1** | 2.9 GiB | ~3.9 GB | Multilingual | Legacy version, not recommended |
| **large-v2** | 2.9 GiB | ~3.9 GB | Multilingual | Previous version, use large-v3 instead |
| **large-v3** | 2.9 GiB | ~3.9 GB | Multilingual | Highest accuracy, slowest |
| **large-v3-turbo** | 1.5 GiB | ~2.1 GB | Multilingual | Optimized for better performance/accuracy ratio |

### Quantized Models

Many models are available in quantized versions (`-q5_0`, `-q8_0`) that use less disk space and memory with minimal accuracy loss:

```bash
# Example quantized models
tiny-q5_0          # 39 MiB vs 75 MiB
base-q5_0          # 75 MiB vs 142 MiB
small-q5_0         # 246 MiB vs 466 MiB
medium-q5_0        # 788 MiB vs 1.5 GiB
large-v3-q5_0      # 1.1 GiB vs 2.9 GiB
large-v3-turbo-q5_0 # 547 MiB vs 1.5 GiB
```

## Download Methods

### Method 1: Using Download Script (Recommended)

```bash
# Download individual models
./models/download-ggml-model.sh tiny
./models/download-ggml-model.sh base
./models/download-ggml-model.sh small
./models/download-ggml-model.sh medium
./models/download-ggml-model.sh large-v3-turbo

# Download English-only versions
./models/download-ggml-model.sh tiny.en
./models/download-ggml-model.sh base.en
./models/download-ggml-model.sh small.en

# Download quantized versions
./models/download-ggml-model.sh tiny-q5_0
./models/download-ggml-model.sh base-q5_0
./models/download-ggml-model.sh large-v3-turbo-q5_0

# List all available models
./models/download-ggml-model.sh
```

### Method 2: Using Make Targets

```bash
# Quick test - downloads model and runs on samples
make tiny.en       # English tiny model
make tiny          # Multilingual tiny model
make base.en       # English base model
make base          # Multilingual base model
make small.en      # English small model
make small         # Multilingual small model
make medium.en     # English medium model
make medium        # Multilingual medium model
make large-v3      # Full large v3 model
make large-v3-turbo # Optimized large v3 turbo model
```

### Method 3: Manual Download

Models can be manually downloaded from Hugging Face:
https://huggingface.co/ggerganov/whisper.cpp

## Model Selection Guide

### For Quick Testing/Development
- **tiny** or **tiny.en**: Fastest, good for testing functionality
- **Memory**: <300 MB, **Speed**: Real-time on most hardware

### For General Use
- **base** or **base.en**: Good balance of speed and accuracy
- **Memory**: ~400 MB, **Speed**: Near real-time on modern CPUs

### For High Accuracy
- **small** or **small.en**: Excellent accuracy with reasonable speed
- **Memory**: ~850 MB, **Speed**: Good performance on modern hardware

### For Best Results
- **medium** or **medium.en**: Very high accuracy
- **Memory**: ~2.1 GB, **Speed**: Requires decent hardware
- **large-v3-turbo**: Best performance/accuracy ratio, same memory as medium

### For Maximum Accuracy (When Speed Doesn't Matter)
- **large-v3**: Highest possible accuracy
- **Memory**: ~3.9 GB, **Speed**: Slowest, requires powerful hardware

## Usage Examples

### Basic Transcription

```bash
# Using tiny model (fastest)
./build/bin/whisper-cli -m models/ggml-tiny.bin -f samples/jfk.wav

# Using base model (good balance)
./build/bin/whisper-cli -m models/ggml-base.bin -f samples/jfk.wav

# Using large-v3-turbo (best performance/accuracy)
./build/bin/whisper-cli -m models/ggml-large-v3-turbo.bin -f samples/jfk.wav
```

### Advanced Features

```bash
# Word-level timestamps
./build/bin/whisper-cli -m models/ggml-base.bin -f samples/jfk.wav -ml 1

# Speaker diarization (requires small.en-tdrz model)
./build/bin/whisper-cli -m models/ggml-small.en-tdrz.bin -f samples/jfk.wav -tdrz

# Color-coded confidence scores
./build/bin/whisper-cli -m models/ggml-base.bin -f samples/jfk.wav --print-colors

# Karaoke-style video output
./build/bin/whisper-cli -m models/ggml-base.bin -f samples/jfk.wav -owts
```

### Using Quantized Models

```bash
# Download and use quantized model
./models/download-ggml-model.sh base-q5_0
./build/bin/whisper-cli -m models/ggml-base-q5_0.bin -f samples/jfk.wav

# Create your own quantized model
./build/bin/quantize models/ggml-base.bin models/ggml-base-q5_0.bin q5_0
```

## Model Management

### Check Available Models

```bash
# List all downloaded models
ls -lh models/ggml-*.bin

# Check model file sizes
du -h models/ggml-*.bin
```

### Storage Requirements

- **All main models** (tiny, base, small, medium, large-v3-turbo): ~3.4 GB
- **All quantized versions**: ~1.8 GB
- **Individual model range**: 75 MB - 1.6 GB

### Memory Requirements

- **tiny/base**: <400 MB RAM
- **small**: ~850 MB RAM
- **medium/large-v3-turbo**: ~2.1 GB RAM
- **large-v3**: ~3.9 GB RAM

## Performance Tips

1. **Use quantized models** for limited memory/storage
2. **Start with tiny/base** for testing, scale up as needed
3. **large-v3-turbo** offers best accuracy/speed ratio
4. **English-only models** (.en) are slightly more accurate for English
5. **Enable hardware acceleration** (CUDA, Metal, OpenBLAS) for better performance

## Troubleshooting

### Model Not Found
```bash
# Ensure you're in the correct directory
cd whisper.cpp

# Check if model exists
ls -la models/ggml-base.bin

# Re-download if missing
./models/download-ggml-model.sh base
```

### Memory Issues
```bash
# Use smaller model or quantized version
./models/download-ggml-model.sh tiny-q5_0
./build/bin/whisper-cli -m models/ggml-tiny-q5_0.bin -f audio.wav
```

### Slow Performance
```bash
# Enable hardware acceleration if available
cmake -B build -DGGML_CUDA=1    # NVIDIA GPU
cmake -B build -DGGML_BLAS=1     # OpenBLAS
cmake -B build -DWHISPER_COREML=1 # Apple Silicon
```

## Special Models

### Voice Activity Detection (VAD)

```bash
# Download VAD model
./models/download-vad-model.sh silero-v5.1.2

# Use VAD for faster processing
./build/bin/whisper-cli -vm models/ggml-silero-v5.1.2.bin --vad -f samples/jfk.wav -m models/ggml-base.bin
```

### Test Models

The repository includes smaller test models in `models/for-tests-*` for development and testing:
- `for-tests-ggml-tiny.bin`
- `for-tests-ggml-base.bin`
- `for-tests-ggml-small.bin`
- `for-tests-ggml-medium.bin`
- `for-tests-ggml-large.bin`

These are smaller versions suitable for automated testing and development.