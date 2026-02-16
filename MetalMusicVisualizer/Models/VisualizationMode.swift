//
//  VisualizationMode.swift
//  MetalMusicVisualizer
//
//  Copyright © 2026 Metal Music Visualizer. All rights reserved.
//  Licensed under the Apache License, Version 2.0

import Foundation

enum VisualizationMode: String, CaseIterable, Identifiable {
    case spectrum = "spectrum"
    case waveform = "waveform"
    case particles = "particles"
    case circular = "circular"
    case bars = "bars"
    case tunnel = "tunnel"
    
    var id: String { rawValue }
    
    var displayName: String {
        switch self {
        case .spectrum: return "Spectrum Analyzer"
        case .waveform: return "Waveform"
        case .particles: return "Particles"
        case .circular: return "Circular"
        case .bars: return "3D Bars"
        case .tunnel: return "Tunnel"
        }
    }
    
    var icon: String {
        switch self {
        case .spectrum: return "waveform"
        case .waveform: return "waveform.path"
        case .particles: return "sparkles"
        case .circular: return "circle.hexagongrid"
        case .bars: return "chart.bar.fill"
        case .tunnel: return "rotate.3d"
        }
    }
}

// MARK: - Color Scheme
enum VisualizerColorScheme: String, CaseIterable, Identifiable {
    case rainbow = "rainbow"
    case fire = "fire"
    case ocean = "ocean"
    case neon = "neon"
    case monochrome = "monochrome"
    case purple = "purple"
    
    var id: String { rawValue }
    
    var displayName: String {
        rawValue.capitalized
    }
}
