# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

**whisper.cpp** is a high-performance, plain C/C++ implementation of OpenAI's Whisper automatic speech recognition (ASR) model. It provides a lightweight, dependency-free framework for running Whisper inference across multiple platforms with various hardware acceleration options.

### Key Features:
- Pure C/C++ implementation with no external dependencies
- Cross-platform support (macOS, iOS, Android, Linux, Windows, WebAssembly)
- Hardware acceleration (Apple Silicon, NVIDIA CUDA, Vulkan, OpenBLAS, OpenVINO, Ascend NPU)
- Multiple model sizes (tiny, base, small, medium, large)
- Integer quantization support
- Real-time audio processing capabilities
- Voice Activity Detection (VAD) integration

## Build System & Commands

### Primary Build Commands:
```bash
# Standard CMake build
cmake -B build
cmake --build build -j --config Release

# Quick test with base.en model (downloads and runs on samples)
make base.en

# Transcribe an audio file
./build/bin/whisper-cli -m models/ggml-base.en.bin -f samples/jfk.wav

# Download additional audio samples
make samples
```

### Model-Specific Build Targets:
```bash
make tiny.en    make tiny
make base.en    make base
make small.en   make small
make medium.en  make medium
make large-v1   make large-v2   make large-v3   make large-v3-turbo
```

### Key Build Configuration Options:
- `WHISPER_BUILD_TESTS`: Enable test compilation
- `WHISPER_BUILD_EXAMPLES`: Build example applications
- `WHISPER_FFMPEG`: Enable FFmpeg support for additional audio formats
- `WHISPER_SDL2`: Enable SDL2 for real-time audio capture
- `GGML_CUDA`: Enable NVIDIA GPU acceleration
- `GGML_BLAS`: Enable OpenBLAS acceleration
- `WHISPER_COREML`: Enable Apple Core ML support
- `WHISPER_OPENVINO`: Enable OpenVINO support

### Hardware-Specific Builds:
```bash
# NVIDIA GPU
cmake -B build -DGGML_CUDA=1

# Apple Silicon Core ML
cmake -B build -DWHISPER_COREML=1

# OpenBLAS CPU acceleration
cmake -B build -DGGML_BLAS=1

# OpenVINO (Intel)
cmake -B build -DWHISPER_OPENVINO=1

# Vulkan GPU
cmake -B build -DGGML_VULKAN=1
```

## Testing Infrastructure

### Test Structure:
- Unit tests in `/tests/` directory
- Integration tests with different model sizes
- VAD (Voice Activity Detection) tests
- Language-specific test data

### Test Commands:
```bash
# Run CTest suite
cd build && ctest

# Run integration tests manually
./tests/run-tests.sh base.en 4

# Run specific test categories
ctest -L "tiny"    # Test tiny models
ctest -L "base"    # Test base models
ctest -L "unit"    # Run unit tests
```

### Test Data:
- Pre-converted test models in `/models/for-tests-*`
- Sample audio files in `/samples/`
- Reference transcriptions for validation in `/tests/`

## Architecture & Components

### Core Structure:
```
whisper.cpp/
├── include/whisper.h          # Main C API header
├── src/whisper.cpp           # Core implementation
├── ggml/                     # Machine learning backend
├── examples/                 # Example applications
├── tests/                    # Test suite
├── models/                   # Model conversion & download scripts
└── bindings/                 # Language bindings
```

### Key Components:
1. **Core Library** (`src/whisper.cpp`): Main inference engine
2. **GGML Backend** (`ggml/`): Tensor computation framework
3. **Examples** (`examples/`):
   - `whisper-cli`: Command-line transcription tool
   - `whisper-stream`: Real-time microphone processing
   - `whisper-server`: HTTP API server
   - `whisper-bench`: Performance benchmarking
   - `whisper-command`: Voice command assistant

### API Usage Pattern:
```c
// Basic usage pattern
whisper_context_params cparams = whisper_context_default_params();
struct whisper_context * ctx = whisper_init_from_file_with_params("model.bin", cparams);

if (whisper_full(ctx, wparams, pcmf32.data(), pcmf32.size()) != 0) {
    // handle error
}

const int n_segments = whisper_full_n_segments(ctx);
for (int i = 0; i < n_segments; ++i) {
    const char * text = whisper_full_get_segment_text(ctx, i);
    // process text
}

whisper_free(ctx);
```

## Development Considerations

### Key Development Patterns:
1. **Zero runtime allocations**: All memory allocated during initialization
2. **Thread-safe design**: Context objects not shareable between threads
3. **Platform-specific optimizations**: NEON, AVX, VSX intrinsics
4. **Hardware abstraction**: GGML backend handles different compute targets

### Model Management:
- Models converted from PyTorch to custom `ggml` format
- Quantization support (Q4_0, Q5_0, Q8_0 methods)
- Download scripts for pre-converted models
- Memory usage ranges from ~273MB (tiny) to ~3.9GB (large)

### Audio Processing:
- 16kHz sample rate requirement
- PCM float32 input format
- Automatic resampling support via FFmpeg
- Real-time chunking capabilities

## Advanced Features

### Special Capabilities:
- **Word-level timestamps**: `-ml 1` parameter
- **Speaker segmentation**: TinyDiarize support (`-tdrz` flag)
- **Karaoke generation**: Video output with word highlighting (`-owts`)
- **Grammar-based decoding**: Constrain output with grammars
- **Confidence scoring**: Color-coded transcription confidence (`--print-colors`)
- **VAD integration**: Automatic speech segment detection (`--vad`)

### Voice Activity Detection:
```bash
# Download VAD model
./models/download-vad-model.sh silero-v5.1.2

# Use VAD for faster processing
./build/bin/whisper-cli -vm models/ggml-silero-v5.1.2.bin --vad -f samples/jfk.wav -m models/ggml-base.en.bin
```

### Quantization:
```bash
# Quantize a model
./build/bin/quantize models/ggml-base.en.bin models/ggml-base.en-q5_0.bin q5_0

# Use quantized model
./build/bin/whisper-cli -m models/ggml-base.en-q5_0.bin -f samples/jfk.wav
```

## Platform-Specific Optimizations

### Apple Silicon:
- Metal, Core ML, Accelerate framework support
- Significant speedup via ANE (Apple Neural Engine)

### NVIDIA GPU:
- CUDA kernels and cuBLAS integration
- Specify architecture for newer GPUs: `-DCMAKE_CUDA_ARCHITECTURES="86"`

### Intel:
- OpenVINO support for CPUs and integrated GPUs
- AVX optimizations

### ARM:
- NEON intrinsics support
- Android NDK support

## Memory Usage by Model Size

| Model  | Disk    | Memory |
| ------ | ------- | ------ |
| tiny   | 75 MiB  | ~273 MB |
| base   | 142 MiB | ~388 MB |
| small  | 466 MiB | ~852 MB |
| medium | 1.5 GiB | ~2.1 GB |
| large  | 2.9 GiB | ~3.9 GB |

## Getting Started Workflow

```bash
# Clone and setup
git clone https://github.com/ggml-org/whisper.cpp.git
cd whisper.cpp

# Download model and test
sh ./models/download-ggml-model.sh base.en
cmake -B build
cmake --build build -j --config Release
./build/bin/whisper-cli -m models/ggml-base.en.bin -f samples/jfk.wav

# Run full test suite
cd build && ctest --output-on-failure
```

## Common Development Tasks

### Adding New Hardware Support:
1. Implement backend in GGML (`ggml/` directory)
2. Add CMake build flags
3. Update context initialization in `src/whisper.cpp`

### Creating New Examples:
1. Use `examples/common.h` for shared utilities
2. Follow the established API pattern
3. Add to CMakeLists.txt in `examples/` directory

### Model Conversion:
- Use `models/convert-pt-to-ggml.py` for PyTorch to GGML conversion
- Scripts available for Core ML and OpenVINO formats
- Quantization tools in `examples/quantize/`

This codebase represents a production-ready, high-performance ASR system with comprehensive testing, extensive hardware support, and a clean C API suitable for integration into various applications and platforms.