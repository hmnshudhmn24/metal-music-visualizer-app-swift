//
//  ControlsView.swift
//  MetalMusicVisualizer
//
//  Copyright © 2026 Metal Music Visualizer. All rights reserved.
//  Licensed under the Apache License, Version 2.0

import SwiftUI

struct ControlsView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var audioEngine: AudioEngine
    
    var body: some View {
        VStack(spacing: 16) {
            // Visualization Mode
            HStack(spacing: 12) {
                ForEach(VisualizationMode.allCases) { mode in
                    Button {
                        appState.currentVisualization = mode
                    } label: {
                        VStack(spacing: 4) {
                            Image(systemName: mode.icon)
                                .font(.title2)
                            Text(mode.displayName)
                                .font(.caption2)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background(
                            appState.currentVisualization == mode ?
                                .blue.opacity(0.3) : .clear
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                    .buttonStyle(.plain)
                }
            }
            
            Divider()
            
            // Parameters
            VStack(alignment: .leading, spacing: 12) {
                // Sensitivity
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text("Sensitivity")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Spacer()
                        Text(String(format: "%.1f", appState.sensitivity))
                            .font(.caption.monospacedDigit())
                    }
                    
                    Slider(value: $appState.sensitivity, in: 0.1...3.0)
                        .tint(.blue)
                }
                
                // Color Scheme
                VStack(alignment: .leading, spacing: 4) {
                    Text("Color Scheme")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    
                    Picker("Color Scheme", selection: $appState.colorScheme) {
                        ForEach(VisualizerColorScheme.allCases) { scheme in
                            Text(scheme.displayName).tag(scheme)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                
                // Effects
                HStack(spacing: 16) {
                    Toggle("Bloom", isOn: $appState.enableBloom)
                        .toggleStyle(.switch)
                        .font(.caption)
                    
                    if appState.enableBloom {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Intensity: \(Int(appState.bloomIntensity * 100))%")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                            Slider(value: $appState.bloomIntensity, in: 0...1)
                                .frame(width: 100)
                        }
                    }
                }
                
                // Motion Blur
                Toggle("Motion Blur", isOn: $appState.enableMotionBlur)
                    .toggleStyle(.switch)
                    .font(.caption)
            }
            
            Divider()
            
            // Audio Controls
            HStack(spacing: 16) {
                Button {
                    if audioEngine.isRunning {
                        audioEngine.stop()
                    } else {
                        audioEngine.start()
                    }
                } label: {
                    Label(
                        audioEngine.isRunning ? "Stop" : "Start",
                        systemImage: audioEngine.isRunning ? "stop.fill" : "play.fill"
                    )
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(audioEngine.isRunning ? .red : .green)
                
                Button {
                    if appState.isRecording {
                        appState.stopRecording()
                    } else {
                        appState.startRecording()
                    }
                } label: {
                    Label(
                        appState.isRecording ? "Stop Recording" : "Record",
                        systemImage: appState.isRecording ? "stop.circle.fill" : "record.circle"
                    )
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .tint(appState.isRecording ? .orange : .red)
            }
            
            // Audio Level Meter
            if audioEngine.isRunning {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Audio Level")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    
                    GeometryReader { geometry in
                        ZStack(alignment: .leading) {
                            Rectangle()
                                .fill(.gray.opacity(0.3))
                            
                            Rectangle()
                                .fill(
                                    LinearGradient(
                                        colors: [.green, .yellow, .red],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .frame(width: geometry.size.width * CGFloat(audioEngine.currentLevel))
                        }
                    }
                    .frame(height: 8)
                    .clipShape(Capsule())
                }
            }
        }
        .padding()
    }
}

#Preview {
    ControlsView()
        .environmentObject(AppState())
        .environmentObject(AudioEngine())
        .frame(width: 600)
}
