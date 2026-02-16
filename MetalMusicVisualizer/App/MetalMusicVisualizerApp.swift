//
//  MetalMusicVisualizerApp.swift
//  MetalMusicVisualizer
//
//  Created on 2026.
//  Copyright © 2026 Metal Music Visualizer. All rights reserved.
//
//  Licensed under the Apache License, Version 2.0

import SwiftUI

@main
struct MetalMusicVisualizerApp: App {
    @StateObject private var appState = AppState()
    @StateObject private var audioEngine = AudioEngine()
    @StateObject private var midiManager = MIDIManager()
    
    var body: some Scene {
        WindowGroup {
            MainView()
                .environmentObject(appState)
                .environmentObject(audioEngine)
                .environmentObject(midiManager)
        }
        .commands {
            CommandGroup(replacing: .newItem) {
                Button("Start Audio") {
                    audioEngine.start()
                }
                .keyboardShortcut("a", modifiers: .command)
                
                Button("Stop Audio") {
                    audioEngine.stop()
                }
                .keyboardShortcut("s", modifiers: .command)
                
                Divider()
                
                Button("Start Recording") {
                    appState.startRecording()
                }
                .keyboardShortcut("r", modifiers: .command)
            }
        }
        
        Settings {
            SettingsView()
                .environmentObject(appState)
                .environmentObject(audioEngine)
        }
    }
}

// MARK: - App State
class AppState: ObservableObject {
    @Published var currentVisualization: VisualizationMode = .spectrum
    @Published var isRecording = false
    @Published var recordingProgress: Double = 0
    @Published var sensitivity: Float = 1.0
    @Published var colorScheme: VisualizerColorScheme = .rainbow
    @Published var showControls = true
    
    // Graphics settings
    @Published var enableBloom = true
    @Published var bloomIntensity: Float = 0.5
    @Published var enableMotionBlur = false
    @Published var particleCount: Int = 1000
    
    init() {
        loadSettings()
    }
    
    func startRecording() {
        isRecording = true
        recordingProgress = 0
    }
    
    func stopRecording() {
        isRecording = false
    }
    
    private func loadSettings() {
        // Load from UserDefaults
        if let modeRaw = UserDefaults.standard.string(forKey: "visualizationMode"),
           let mode = VisualizationMode(rawValue: modeRaw) {
            currentVisualization = mode
        }
        
        sensitivity = UserDefaults.standard.float(forKey: "sensitivity")
        if sensitivity == 0 { sensitivity = 1.0 }
        
        enableBloom = UserDefaults.standard.bool(forKey: "enableBloom")
        bloomIntensity = UserDefaults.standard.float(forKey: "bloomIntensity")
        if bloomIntensity == 0 { bloomIntensity = 0.5 }
    }
    
    func saveSettings() {
        UserDefaults.standard.set(currentVisualization.rawValue, forKey: "visualizationMode")
        UserDefaults.standard.set(sensitivity, forKey: "sensitivity")
        UserDefaults.standard.set(enableBloom, forKey: "enableBloom")
        UserDefaults.standard.set(bloomIntensity, forKey: "bloomIntensity")
    }
}
