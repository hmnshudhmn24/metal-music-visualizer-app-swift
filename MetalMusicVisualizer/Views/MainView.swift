//
//  MainView.swift
//  MetalMusicVisualizer
//
//  Copyright © 2026 Metal Music Visualizer. All rights reserved.
//  Licensed under the Apache License, Version 2.0

import SwiftUI
import MetalKit

struct MainView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var audioEngine: AudioEngine
    @EnvironmentObject var midiManager: MIDIManager
    
    var body: some View {
        ZStack {
            // Metal visualization
            MetalVisualizationView()
                .environmentObject(appState)
                .environmentObject(audioEngine)
            
            // Controls overlay
            if appState.showControls {
                VStack {
                    Spacer()
                    ControlsView()
                        .environmentObject(appState)
                        .environmentObject(audioEngine)
                        .padding()
                        .background(.ultraThinMaterial)
                }
            }
            
            // Recording indicator
            if appState.isRecording {
                VStack {
                    HStack {
                        Spacer()
                        RecordingIndicator(progress: appState.recordingProgress)
                            .padding()
                    }
                    Spacer()
                }
            }
        }
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    appState.showControls.toggle()
                } label: {
                    Image(systemName: appState.showControls ? "eye.slash" : "eye")
                }
            }
        }
    }
}

// MARK: - Metal Visualization View
struct MetalVisualizationView: NSViewRepresentable {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var audioEngine: AudioEngine
    
    func makeNSView(context: Context) -> MTKView {
        let metalView = MTKView()
        metalView.preferredFramesPerSecond = 60
        metalView.enableSetNeedsDisplay = false
        metalView.isPaused = false
        
        if let renderer = MetalRenderer(metalView: metalView) {
            metalView.delegate = renderer
            context.coordinator.renderer = renderer
        }
        
        return metalView
    }
    
    func updateNSView(_ nsView: MTKView, context: Context) {
        // Update renderer with current data
        context.coordinator.renderer?.frequencyData = audioEngine.frequencyData
        context.coordinator.renderer?.visualizationMode = appState.currentVisualization
        context.coordinator.renderer?.colorScheme = appState.colorScheme
        context.coordinator.renderer?.sensitivity = appState.sensitivity
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator()
    }
    
    class Coordinator {
        var renderer: MetalRenderer?
    }
}

// MARK: - Recording Indicator
struct RecordingIndicator: View {
    let progress: Double
    
    var body: some View {
        VStack(spacing: 8) {
            HStack(spacing: 8) {
                Circle()
                    .fill(.red)
                    .frame(width: 12, height: 12)
                    .overlay {
                        Circle()
                            .fill(.red.opacity(0.5))
                            .scaleEffect(1.5)
                            .animation(.easeInOut(duration: 1).repeatForever(), value: true)
                    }
                
                Text("Recording")
                    .font(.headline)
                    .foregroundStyle(.white)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(.red.opacity(0.8), in: Capsule())
            
            if progress > 0 {
                ProgressView(value: progress)
                    .frame(width: 200)
            }
        }
    }
}

#Preview {
    MainView()
        .environmentObject(AppState())
        .environmentObject(AudioEngine())
        .environmentObject(MIDIManager())
}
