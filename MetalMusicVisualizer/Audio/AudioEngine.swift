//
//  AudioEngine.swift
//  MetalMusicVisualizer
//
//  Copyright © 2026 Metal Music Visualizer. All rights reserved.
//  Licensed under the Apache License, Version 2.0

import Foundation
import AVFoundation
import Combine

class AudioEngine: ObservableObject {
    @Published var isRunning = false
    @Published var currentLevel: Float = 0
    @Published var frequencyData: [Float] = Array(repeating: 0, count: 512)
    
    private var engine: AVAudioEngine!
    private var inputNode: AVAudioInputNode!
    private var fftAnalyzer: FFTAnalyzer!
    private var beatDetector: BeatDetector!
    
    private let sampleRate: Double = 44100
    private let bufferSize: AVAudioFrameCount = 1024
    
    init() {
        setupAudioEngine()
    }
    
    // MARK: - Setup
    private func setupAudioEngine() {
        engine = AVAudioEngine()
        inputNode = engine.inputNode
        fftAnalyzer = FFTAnalyzer(sampleRate: Float(sampleRate), fftSize: 2048)
        beatDetector = BeatDetector()
        
        let format = inputNode.outputFormat(forBus: 0)
        
        inputNode.installTap(onBus: 0, bufferSize: bufferSize, format: format) { [weak self] buffer, time in
            self?.processAudioBuffer(buffer: buffer)
        }
    }
    
    // MARK: - Control
    func start() {
        do {
            try engine.start()
            isRunning = true
        } catch {
            print("Failed to start audio engine: \(error)")
        }
    }
    
    func stop() {
        engine.stop()
        isRunning = false
    }
    
    // MARK: - Audio Processing
    private func processAudioBuffer(buffer: AVAudioPCMBuffer) {
        guard let channelData = buffer.floatChannelData else { return }
        
        let frameLength = Int(buffer.frameLength)
        let samples = Array(UnsafeBufferPointer(start: channelData[0], count: frameLength))
        
        // Calculate RMS level
        let rms = calculateRMS(samples: samples)
        
        // Perform FFT
        let frequencies = fftAnalyzer.analyze(samples: samples)
        
        // Detect beats
        let isBeat = beatDetector.detectBeat(energy: rms)
        
        DispatchQueue.main.async {
            self.currentLevel = rms
            self.frequencyData = frequencies
        }
    }
    
    private func calculateRMS(samples: [Float]) -> Float {
        var sum: Float = 0
        for sample in samples {
            sum += sample * sample
        }
        return sqrt(sum / Float(samples.count))
    }
    
    deinit {
        stop()
    }
}
