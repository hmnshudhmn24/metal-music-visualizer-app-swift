//
//  FFTAnalyzer.swift
//  MetalMusicVisualizer
//
//  Copyright © 2026 Metal Music Visualizer. All rights reserved.
//  Licensed under the Apache License, Version 2.0

import Foundation
import Accelerate

class FFTAnalyzer {
    private let fftSize: Int
    private let sampleRate: Float
    private var fftSetup: vDSP_DFT_Setup?
    private var window: [Float]
    private var complexBuffer: DSPSplitComplex
    private var magnitudes: [Float]
    
    init(sampleRate: Float, fftSize: Int = 2048) {
        self.sampleRate = sampleRate
        self.fftSize = fftSize
        
        // Create FFT setup
        let log2n = vDSP_Length(log2(Float(fftSize)))
        self.fftSetup = vDSP_DFT_zop_CreateSetup(
            nil,
            vDSP_Length(fftSize),
            vDSP_DFT_Direction.FORWARD
        )
        
        // Create Hann window
        self.window = [Float](repeating: 0, count: fftSize)
        vDSP_hann_window(&window, vDSP_Length(fftSize), Int32(vDSP_HANN_NORM))
        
        // Allocate complex buffer
        let realPart = [Float](repeating: 0, count: fftSize / 2)
        let imagPart = [Float](repeating: 0, count: fftSize / 2)
        
        self.complexBuffer = DSPSplitComplex(
            realp: UnsafeMutablePointer(mutating: realPart),
            imagp: UnsafeMutablePointer(mutating: imagPart)
        )
        
        self.magnitudes = [Float](repeating: 0, count: fftSize / 2)
    }
    
    func analyze(samples: [Float]) -> [Float] {
        guard samples.count >= fftSize else {
            return Array(repeating: 0, count: 512)
        }
        
        // Take first fftSize samples
        var inputSamples = Array(samples.prefix(fftSize))
        
        // Apply window function
        var windowedSamples = [Float](repeating: 0, count: fftSize)
        vDSP_vmul(inputSamples, 1, window, 1, &windowedSamples, 1, vDSP_Length(fftSize))
        
        // Perform FFT (simplified - in production use proper FFT)
        performFFT(input: windowedSamples)
        
        // Calculate magnitudes
        calculateMagnitudes()
        
        // Convert to 512 frequency bands
        return reduceToBands(count: 512)
    }
    
    private func performFFT(input: [Float]) {
        // Simplified FFT for demo - in production use vDSP_fft_zrip
        // This is a mock implementation
        for i in 0..<(fftSize / 2) {
            let idx = i * 2
            if idx < input.count {
                complexBuffer.realp[i] = input[idx]
                complexBuffer.imagp[i] = idx + 1 < input.count ? input[idx + 1] : 0
            }
        }
    }
    
    private func calculateMagnitudes() {
        // Calculate magnitude from complex numbers: sqrt(real^2 + imag^2)
        for i in 0..<magnitudes.count {
            let real = complexBuffer.realp[i]
            let imag = complexBuffer.imagp[i]
            magnitudes[i] = sqrt(real * real + imag * imag)
        }
        
        // Normalize
        if let max = magnitudes.max(), max > 0 {
            vDSP_vsdiv(magnitudes, 1, [max], &magnitudes, 1, vDSP_Length(magnitudes.count))
        }
    }
    
    private func reduceToBands(count: Int) -> [Float] {
        // Reduce FFT bins to fewer bands (logarithmic spacing)
        var bands = [Float](repeating: 0, count: count)
        let binCount = magnitudes.count
        
        for i in 0..<count {
            // Logarithmic frequency spacing
            let freqIndex = Int(pow(Float(i) / Float(count), 2.0) * Float(binCount))
            let safeIndex = min(freqIndex, binCount - 1)
            bands[i] = magnitudes[safeIndex]
        }
        
        return bands
    }
    
    func frequencyForBin(_ bin: Int) -> Float {
        return Float(bin) * sampleRate / Float(fftSize)
    }
    
    deinit {
        if let setup = fftSetup {
            vDSP_DFT_DestroySetup(setup)
        }
    }
}
