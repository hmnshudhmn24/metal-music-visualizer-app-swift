//
//  BeatDetector.swift
//  MetalMusicVisualizer
//
//  Copyright © 2026 Metal Music Visualizer. All rights reserved.
//  Licensed under the Apache License, Version 2.0

import Foundation

class BeatDetector {
    private var energyHistory: [Float] = []
    private let historySize = 43 // ~1 second at 44.1kHz with 1024 buffer
    private var lastBeatTime: TimeInterval = 0
    private let minimumBeatInterval: TimeInterval = 0.15 // 150ms debounce
    
    func detectBeat(energy: Float) -> Bool {
        // Add current energy to history
        energyHistory.append(energy)
        if energyHistory.count > historySize {
            energyHistory.removeFirst()
        }
        
        guard energyHistory.count == historySize else {
            return false
        }
        
        // Calculate average energy
        let averageEnergy = energyHistory.reduce(0, +) / Float(energyHistory.count)
        
        // Check for beat: energy > 1.3x average
        let threshold = averageEnergy * 1.3
        let currentTime = Date().timeIntervalSince1970
        let timeSinceLastBeat = currentTime - lastBeatTime
        
        if energy > threshold && timeSinceLastBeat > minimumBeatInterval {
            lastBeatTime = currentTime
            return true
        }
        
        return false
    }
}
