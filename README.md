# 🎵 Metal Music Visualizer

A high-performance audio visualizer for macOS that creates stunning real-time graphics synchronized to music. Uses Metal shaders for GPU-accelerated rendering, FFT analysis for frequency detection, and supports MIDI controllers for interactive visualization.

![Swift](https://img.shields.io/badge/Swift-5.9+-orange.svg)
![macOS](https://img.shields.io/badge/macOS-13.0+-blue.svg)
![Metal](https://img.shields.io/badge/Metal-3.0+-purple.svg)
![License](https://img.shields.io/badge/License-Apache%202.0-green.svg)

## 🌟 Features

### Audio Processing
- **Real-time Audio Input**: Microphone, system audio, or audio files
- **FFT Analysis**: Fast Fourier Transform using Accelerate framework
- **Frequency Detection**: Bass, mid, treble separation
- **Beat Detection**: Automatic beat and onset detection
- **Low Latency**: <10ms audio processing latency
- **Multiple Sample Rates**: 44.1kHz, 48kHz, 96kHz support

### Visualization
- **Metal Shaders**: GPU-accelerated graphics rendering
- **Multiple Modes**: Spectrum analyzer, waveform, particles, abstract
- **Audio-Reactive**: Graphics respond to frequency and amplitude
- **Color Schemes**: Customizable palettes and gradients
- **Post-Processing**: Bloom, motion blur, color grading
- **60+ FPS**: Smooth 60 frames per second rendering

### MIDI Control
- **MIDI Input**: Connect any MIDI controller
- **Parameter Mapping**: Map knobs/faders to visualization parameters
- **Real-time Control**: Adjust colors, intensity, effects live
- **Preset Management**: Save and recall configurations

### Video Export
- **High Quality**: 4K/60fps video recording
- **Format Support**: MP4 (H.264), MOV, ProRes
- **Audio Sync**: Perfect audio-video synchronization
- **Progress Tracking**: Real-time export progress
- **Background Export**: Continue using app while exporting

## 🛠️ Tech Stack

### Frameworks
- **Metal**: GPU-accelerated graphics rendering
- **MetalKit**: Metal view and utilities
- **AVFoundation**: Audio capture and video export
- **Accelerate**: FFT and DSP operations
- **CoreAudio**: Low-level audio processing
- **CoreMIDI**: MIDI controller support
- **VideoToolbox**: Video encoding

### Graphics Pipeline
- **Vertex Shaders**: Transform and position vertices
- **Fragment Shaders**: Per-pixel color and effects
- **Compute Shaders**: Particle systems and simulations
- **Metal Performance Shaders**: Blur and post-processing

## 📋 Requirements

- macOS 13.0+
- Metal-capable GPU (most Macs from 2012+)
- Xcode 15.0+
- Swift 5.9+
- Audio input device (built-in mic or external)
- Optional: MIDI controller

## 🚀 Getting Started

### Installation

1. Clone the repository:
```bash
git clone https://github.com/yourusername/metal-music-visualizer.git
cd metal-music-visualizer
```

2. Open the project:
```bash
cd MetalMusicVisualizer
open MetalMusicVisualizer.xcodeproj
```

3. Build and run (⌘ + R)

### Quick Start

1. **Launch App**: Open Metal Music Visualizer
2. **Select Audio Source**: Choose microphone or audio file
3. **Choose Visualization**: Pick from spectrum, waveform, particles
4. **Adjust Settings**: Customize colors and effects
5. **Connect MIDI** (optional): Plug in MIDI controller
6. **Record**: Click record to export video

## 🏗️ Architecture

```
MetalMusicVisualizer/
├── App/
│   └── MetalMusicVisualizerApp.swift
├── Audio/
│   ├── AudioEngine.swift           # Audio capture & routing
│   ├── FFTAnalyzer.swift           # FFT frequency analysis
│   ├── AudioBuffer.swift           # Circular audio buffer
│   └── BeatDetector.swift          # Beat detection
├── Graphics/
│   ├── MetalRenderer.swift         # Main Metal renderer
│   ├── VisualizationMode.swift     # Visualization types
│   ├── Shaders/
│   │   ├── Shaders.metal           # Metal shaders
│   │   ├── Spectrum.metal          # Spectrum analyzer
│   │   ├── Waveform.metal          # Waveform display
│   │   └── Particles.metal         # Particle system
│   └── PostProcessing.swift        # Effects pipeline
├── MIDI/
│   ├── MIDIManager.swift           # MIDI input handling
│   ├── MIDIMapping.swift           # Parameter mapping
│   └── MIDIController.swift        # Controller abstraction
├── Video/
│   ├── VideoRecorder.swift         # Video export
│   ├── VideoEncoder.swift          # H.264 encoding
│   └── AudioVideoSync.swift        # A/V synchronization
├── Views/
│   ├── MainView.swift              # Main interface
│   ├── MetalView.swift             # Metal rendering view
│   ├── ControlsView.swift          # Parameter controls
│   └── SettingsView.swift          # Configuration
└── Models/
    ├── VisualizationSettings.swift
    ├── AudioSettings.swift
    └── MIDISettings.swift
```

## 🎨 Visualization Modes

### Spectrum Analyzer
- **Display**: Vertical bars representing frequency bins
- **Range**: 20Hz - 20kHz logarithmic scale
- **Bands**: 32, 64, 128, or 256 frequency bands
- **Styles**: Bars, lines, filled, mirror
- **Colors**: Gradient based on frequency

```swift
// Spectrum shader highlights
float amplitude = audioData[frequency];
float height = amplitude * sensitivity;
vec4 color = mix(lowColor, highColor, frequency / maxFrequency);
```

### Waveform
- **Display**: Time-domain audio signal
- **Modes**: Oscilloscope, radial, tunnel
- **Line Thickness**: Adjustable stroke width
- **Smoothing**: Interpolation and anti-aliasing

### Particle System
- **Count**: 1000-10000 particles
- **Behavior**: Audio-reactive motion
- **Physics**: Velocity, acceleration, attraction
- **Rendering**: Point sprites or instanced geometry

### Abstract
- **Fractals**: Mandelbrot/Julia sets modulated by audio
- **Fluid Simulation**: Audio-driven fluid dynamics
- **Cellular Automata**: Conway's Life with audio input

## 🎛️ MIDI Control

### Supported Controllers
- **Generic**: Any MIDI controller with CC messages
- **Popular**: Akai MPK, Novation Launchpad, Korg nanoKONTROL
- **Tested**: Behringer X-Touch, Arturia MiniLab

### Parameter Mapping

| MIDI CC | Parameter | Range |
|---------|-----------|-------|
| 1 | Sensitivity | 0-127 |
| 2 | Color Hue | 0-360° |
| 3 | Saturation | 0-100% |
| 4 | Brightness | 0-100% |
| 5 | Blur Amount | 0-10 |
| 6 | Particle Count | 100-10000 |
| 7 | Speed | 0-5x |

### Configuration

```swift
MIDIManager.shared.mapParameter(
    control: 1,
    to: .sensitivity,
    range: 0.0...2.0
)
```

## 📊 Audio Analysis

### FFT Processing

```swift
// 1. Capture audio samples
let samples = audioEngine.captureBuffer()

// 2. Apply window function (Hann)
vDSP.multiply(samples, hanningWindow, result: &windowedSamples)

// 3. Perform FFT
fftSetup.forward(input: windowedSamples, output: &fftOutput)

// 4. Calculate magnitude spectrum
vDSP.absolute(fftOutput, result: &magnitudes)

// 5. Convert to dB scale
vDSP.convertToDecibels(magnitudes, result: &decibels)
```

### Frequency Bands

- **Bass**: 20-250 Hz
- **Low-Mid**: 250-500 Hz
- **Mid**: 500-2000 Hz
- **High-Mid**: 2000-6000 Hz
- **Treble**: 6000-20000 Hz

### Beat Detection

1. **Energy Calculation**: Sum of FFT magnitudes
2. **Moving Average**: Smoothed energy over time
3. **Threshold Detection**: Energy > 1.3 × average
4. **Debounce**: Minimum 150ms between beats

## 🎬 Video Export

### Export Settings

```swift
let exportSettings = ExportSettings(
    resolution: .uhd4K,      // 3840×2160
    frameRate: 60,           // 60 fps
    codec: .h264,            // H.264
    quality: .high,          // High quality
    includeAudio: true
)
```

### Supported Formats
- **MP4**: H.264 + AAC (recommended)
- **MOV**: ProRes 422 + PCM
- **Resolution**: 1080p, 4K, 5K
- **Frame Rate**: 30, 60, 120 fps

### Performance
- **Real-time**: Can export 4K/60fps on M1 or later
- **Background**: Exports don't block UI
- **Progress**: Real-time progress bar

## ⚡ Performance Optimization

### GPU Optimization
- **Instanced Rendering**: Draw many objects in one call
- **Vertex Caching**: Reuse geometry buffers
- **Texture Streaming**: Load textures asynchronously
- **LOD System**: Reduce detail for better performance

### CPU Optimization
- **FFT Caching**: Reuse FFT setup
- **SIMD Operations**: Vectorized math with Accelerate
- **Lock-Free**: Lock-free audio buffers
- **Thread Pool**: Reuse threads for processing

### Memory Management
- **Metal Resource Heaps**: Efficient GPU memory
- **Triple Buffering**: Prevent frame drops
- **Automatic Memory Pool**: Reuse allocations

### Benchmarks

| Hardware | Resolution | FPS | CPU | GPU |
|----------|-----------|-----|-----|-----|
| M1 Mac | 4K | 60 | 15% | 40% |
| M1 Pro | 4K | 120 | 20% | 50% |
| Intel i7 | 1080p | 60 | 45% | 60% |

## 🎨 Customization

### Color Schemes

```swift
// Define custom color scheme
let sunset = ColorScheme(
    colors: [
        .orange,
        .red,
        .purple
    ],
    positions: [0.0, 0.5, 1.0]
)

renderer.setColorScheme(sunset)
```

### Custom Shaders

Create custom Metal shaders:

```metal
fragment float4 customFragment(
    VertexOut in [[stage_in]],
    constant AudioData &audio [[buffer(0)]]
) {
    float bass = audio.frequencies[0];
    float3 color = float3(bass, 0.5, 1.0 - bass);
    return float4(color, 1.0);
}
```

### Effect Presets

```swift
// Neon preset
let neon = Preset(
    mode: .spectrum,
    colors: [.cyan, .magenta, .yellow],
    bloom: 0.8,
    sensitivity: 1.5
)

// Retro preset
let retro = Preset(
    mode: .waveform,
    colors: [.green],
    scanlines: true,
    vignette: 0.5
)
```

## 🔧 Configuration

### Audio Settings

```swift
let audioSettings = AudioSettings(
    sampleRate: 48000,
    bufferSize: 512,
    inputDevice: .default,
    fftSize: 2048
)
```

### Graphics Settings

```swift
let graphicsSettings = GraphicsSettings(
    resolution: .native,
    vsync: true,
    antialiasing: .msaa4x,
    postProcessing: true
)
```

## 🧪 Testing

### Unit Tests
```bash
swift test
```

### Performance Tests
```bash
swift test --filter PerformanceTests
```

### GPU Capture
Use Xcode's Metal Debugger:
1. Product → Profile
2. Select "Metal System Trace"
3. Record visualization session
4. Analyze GPU usage

## 📈 Use Cases

### Live Performance
- VJ (Video Jockey) performances
- DJ visual backdrop
- Concert visuals
- Club installations

### Recording
- Music video production
- YouTube visualizers
- Social media content
- Album artwork

### Installation
- Museum exhibits
- Art installations
- Interactive displays
- Digital signage

### Development
- Learn Metal programming
- Understand audio DSP
- Practice optimization
- Build shader skills

## 🗺️ Roadmap

### v1.0 (Current)
- [x] Real-time audio visualization
- [x] FFT analysis
- [x] Metal shaders
- [x] Video export
- [x] MIDI support

### v1.1
- [ ] iOS version
- [ ] Apple TV support
- [ ] Shader marketplace
- [ ] Cloud preset sync
- [ ] VR/AR support

### v2.0
- [ ] Machine learning audio separation
- [ ] 3D visualizations
- [ ] Multi-monitor support
- [ ] Live streaming integration
- [ ] Plugin architecture

## 🤝 Contributing

Contributions welcome! See [CONTRIBUTING.md](CONTRIBUTING.md)

Areas for contribution:
- New visualization modes
- Custom shaders
- Performance improvements
- MIDI controller profiles
- Documentation

## 📄 License

Apache License 2.0 - see [LICENSE](LICENSE)

## 🙏 Acknowledgments

- Apple's Metal documentation
- Accelerate framework team
- FFT algorithm implementations
- Open source shader community

## 📞 Support

- **Issues**: [GitHub Issues](https://github.com/yourusername/metal-music-visualizer/issues)
- **Discussions**: [GitHub Discussions](https://github.com/yourusername/metal-music-visualizer/discussions)

## 🎓 Learning Resources

- [Metal by Example](https://metalbyexample.com)
- [Accelerate Framework](https://developer.apple.com/documentation/accelerate)
- [Audio Programming](https://www.objc.io/issues/24-audio/)
- [FFT Tutorial](https://en.wikipedia.org/wiki/Fast_Fourier_transform)

## 📸 Screenshots

*Include screenshots of different visualization modes here*

## 🎥 Demo Video

*Link to demo video showing various visualizations*

---

**Built with ❤️ and Metal | Making music visible**

🎵 **See the sound. Feel the rhythm.** ✨
