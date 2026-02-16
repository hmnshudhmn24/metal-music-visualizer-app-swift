# Contributing to Metal Music Visualizer

Thank you for your interest in contributing! This document provides guidelines for contributing to the project.

## Getting Started

### Prerequisites
- macOS 13.0+
- Xcode 15.0+
- Metal-capable GPU
- Basic understanding of Metal and audio processing
- Git

### Setup
1. Fork the repository
2. Clone your fork: `git clone https://github.com/yourusername/metal-music-visualizer.git`
3. Open `MetalMusicVisualizer.xcodeproj` in Xcode
4. Build and run (⌘ + R)

## How to Contribute

### Reporting Bugs
- Check existing issues first
- Include macOS version, GPU model, and app version
- Provide steps to reproduce
- Include audio settings and visualization mode
- Attach screenshots or screen recordings if possible

### Feature Requests
- Open an issue with [Feature Request] prefix
- Describe the feature and use case
- Explain how it improves visualization
- Include mockups if applicable

### Pull Requests
1. Create a feature branch: `git checkout -b feature/amazing-feature`
2. Make your changes
3. Test thoroughly (especially performance)
4. Update documentation
5. Commit with clear messages
6. Push and open a PR

## Development Guidelines

### Code Style
- Follow Swift API Design Guidelines
- Use meaningful names
- Add comments for complex algorithms
- Keep shaders well-documented
- Optimize for performance

### Metal Shaders
- Document shader inputs/outputs
- Use descriptive variable names
- Optimize for GPU efficiency
- Test on different GPU architectures
- Profile with Metal Debugger

### Audio Processing
- Maintain low latency (<10ms)
- Use Accelerate framework for DSP
- Test with various audio sources
- Handle edge cases (silence, clipping)

### Testing
- Test on real audio input
- Verify 60 FPS performance
- Check memory usage
- Test video export
- Validate MIDI controller support

## Areas for Contribution

### High Priority
- New visualization modes
- Custom Metal shaders
- Performance optimizations
- Additional audio effects
- Better beat detection

### Medium Priority
- iOS version
- More MIDI mappings
- Shader presets
- Audio file support
- Live streaming

### Advanced
- 3D visualizations
- Machine learning features
- VR/AR support
- Real-time collaboration
- Plugin architecture

## Metal Shader Development

### Adding New Shaders

1. Create shader in `Shaders.metal`:
```metal
fragment float4 myNewShader(
    VertexOut in [[stage_in]],
    constant float *frequencies [[buffer(0)]]
) {
    // Your shader code
    return float4(color, 1.0);
}
```

2. Add visualization mode in `VisualizationMode.swift`
3. Update renderer to use new shader
4. Test and optimize

### Shader Best Practices
- Minimize texture lookups
- Use SIMD operations
- Avoid branching in hot paths
- Profile with Metal Debugger
- Document performance characteristics

## Audio Processing

### FFT Optimization
- Use vDSP for FFT operations
- Cache FFT setup
- Minimize memory allocations
- Use appropriate window functions

### Beat Detection
- Test with various music genres
- Tune sensitivity thresholds
- Implement adaptive algorithms
- Handle tempo changes

## Video Export

### Performance
- Maintain real-time encoding
- Use hardware acceleration
- Monitor memory usage
- Handle long recordings

### Quality
- Support multiple codecs
- Preserve audio quality
- Test at different resolutions
- Validate frame timing

## Documentation

- Update README for new features
- Add inline code documentation
- Update shader documentation
- Create examples for new features

## Testing

### Manual Testing
```bash
# Build and run
⌘ + R

# Profile
⌘ + I (Instruments)
```

### Metal Debugging
1. Product → Profile
2. Select "Metal System Trace"
3. Record visualization session
4. Analyze GPU usage and performance

### Performance Testing
- Test at 4K resolution
- Monitor CPU/GPU usage
- Check frame drops
- Validate memory footprint

## Code Review Process

1. All PRs require review
2. Pass performance tests
3. Maintain 60 FPS
4. Documentation updated
5. No memory leaks

## License

By contributing, you agree that your contributions will be licensed under Apache License 2.0.

## Questions?

Open an issue or discussion on GitHub!

## Recognition

Contributors will be recognized in:
- README.md contributors section
- Release notes
- Documentation

Thank you for making Metal Music Visualizer better! 🎵✨
