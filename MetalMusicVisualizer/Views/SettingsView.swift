//
//  SettingsView.swift
//  MetalMusicVisualizer
//
//  Copyright © 2026 Metal Music Visualizer. All rights reserved.
//  Licensed under the Apache License, Version 2.0

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var audioEngine: AudioEngine
    
    var body: some View {
        TabView {
            AudioSettingsView()
                .environmentObject(audioEngine)
                .tabItem {
                    Label("Audio", systemImage: "waveform")
                }
            
            GraphicsSettingsView()
                .environmentObject(appState)
                .tabItem {
                    Label("Graphics", systemImage: "paintbrush")
                }
            
            ExportSettingsView()
                .tabItem {
                    Label("Export", systemImage: "square.and.arrow.up")
                }
            
            AboutView()
                .tabItem {
                    Label("About", systemImage: "info.circle")
                }
        }
        .frame(width: 500, height: 400)
    }
}

// MARK: - Audio Settings
struct AudioSettingsView: View {
    @EnvironmentObject var audioEngine: AudioEngine
    
    var body: some View {
        Form {
            Section("Input Source") {
                Picker("Device", selection: .constant(0)) {
                    Text("Built-in Microphone").tag(0)
                    Text("Line In").tag(1)
                }
            }
            
            Section("Processing") {
                Toggle("Enable Beat Detection", isOn: .constant(true))
                Toggle("Auto Gain Control", isOn: .constant(false))
            }
            
            Section("FFT Settings") {
                Picker("FFT Size", selection: .constant(2048)) {
                    Text("1024").tag(1024)
                    Text("2048").tag(2048)
                    Text("4096").tag(4096)
                }
                
                Picker("Window Function", selection: .constant(0)) {
                    Text("Hann").tag(0)
                    Text("Hamming").tag(1)
                    Text("Blackman").tag(2)
                }
            }
        }
        .formStyle(.grouped)
    }
}

// MARK: - Graphics Settings
struct GraphicsSettingsView: View {
    @EnvironmentObject var appState: AppState
    
    var body: some View {
        Form {
            Section("Performance") {
                Picker("Frame Rate", selection: .constant(60)) {
                    Text("30 FPS").tag(30)
                    Text("60 FPS").tag(60)
                    Text("120 FPS").tag(120)
                }
                
                Toggle("VSync", isOn: .constant(true))
            }
            
            Section("Effects") {
                Toggle("Bloom", isOn: $appState.enableBloom)
                
                if appState.enableBloom {
                    Slider(value: $appState.bloomIntensity, in: 0...1) {
                        Text("Bloom Intensity")
                    }
                }
                
                Toggle("Motion Blur", isOn: $appState.enableMotionBlur)
            }
            
            Section("Particles") {
                Stepper("Count: \(appState.particleCount)", value: $appState.particleCount, in: 100...10000, step: 100)
            }
        }
        .formStyle(.grouped)
    }
}

// MARK: - Export Settings
struct ExportSettingsView: View {
    @State private var resolution = 0
    @State private var frameRate = 60
    @State private var codec = 0
    
    var body: some View {
        Form {
            Section("Video") {
                Picker("Resolution", selection: $resolution) {
                    Text("1920x1080 (1080p)").tag(0)
                    Text("2560x1440 (1440p)").tag(1)
                    Text("3840x2160 (4K)").tag(2)
                }
                
                Picker("Frame Rate", selection: $frameRate) {
                    Text("30 FPS").tag(30)
                    Text("60 FPS").tag(60)
                    Text("120 FPS").tag(120)
                }
                
                Picker("Codec", selection: $codec) {
                    Text("H.264 (MP4)").tag(0)
                    Text("ProRes 422").tag(1)
                    Text("ProRes 4444").tag(2)
                }
            }
            
            Section("Audio") {
                Toggle("Include Audio", isOn: .constant(true))
                
                Picker("Audio Quality", selection: .constant(0)) {
                    Text("128 kbps").tag(0)
                    Text("256 kbps").tag(1)
                    Text("320 kbps").tag(2)
                }
            }
        }
        .formStyle(.grouped)
    }
}

// MARK: - About View
struct AboutView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "waveform.circle.fill")
                .font(.system(size: 60))
                .foregroundStyle(.blue.gradient)
            
            Text("Metal Music Visualizer")
                .font(.title.bold())
            
            Text("Version 1.0.0")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            
            Divider()
                .padding(.horizontal, 40)
            
            VStack(alignment: .leading, spacing: 12) {
                InfoRow(title: "License", value: "Apache 2.0")
                InfoRow(title: "Framework", value: "Metal + Accelerate")
                InfoRow(title: "Audio Engine", value: "AVFoundation")
            }
            .frame(maxWidth: 300)
            
            Spacer()
            
            Link("GitHub Repository", destination: URL(string: "https://github.com/yourusername/metal-music-visualizer")!)
                .font(.caption)
            
            Text("© 2026 Metal Music Visualizer")
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .padding()
    }
}

// MARK: - Info Row
struct InfoRow: View {
    let title: String
    let value: String
    
    var body: some View {
        HStack {
            Text(title)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .bold()
        }
        .font(.subheadline)
    }
}

#Preview {
    SettingsView()
        .environmentObject(AppState())
        .environmentObject(AudioEngine())
}
