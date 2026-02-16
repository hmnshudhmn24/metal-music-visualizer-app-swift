//
//  MIDIManager.swift
//  MetalMusicVisualizer
//
//  Copyright © 2026 Metal Music Visualizer. All rights reserved.
//  Licensed under the Apache License, Version 2.0

import Foundation
import CoreMIDI

class MIDIManager: ObservableObject {
    @Published var connectedDevices: [String] = []
    @Published var lastControlValue: (Int, Int) = (0, 0) // (controller, value)
    
    private var midiClient: MIDIClientRef = 0
    private var inputPort: MIDIPortRef = 0
    
    var onControlChange: ((Int, Int) -> Void)?
    
    init() {
        setupMIDI()
    }
    
    private func setupMIDI() {
        // Create MIDI client
        let clientName = "MetalMusicVisualizer" as CFString
        var status = MIDIClientCreateWithBlock(clientName, &midiClient) { notification in
            // Handle MIDI notifications
        }
        
        guard status == noErr else {
            print("Failed to create MIDI client: \(status)")
            return
        }
        
        // Create input port
        let portName = "Input" as CFString
        status = MIDIInputPortCreateWithBlock(midiClient, portName, &inputPort) { [weak self] packetList, _ in
            self?.handleMIDIPackets(packetList)
        }
        
        guard status == noErr else {
            print("Failed to create MIDI input port: \(status)")
            return
        }
        
        // Connect to all sources
        connectToAllSources()
    }
    
    private func connectToAllSources() {
        let sourceCount = MIDIGetNumberOfSources()
        var devices: [String] = []
        
        for i in 0..<sourceCount {
            let source = MIDIGetSource(i)
            
            // Get source name
            var name: Unmanaged<CFString>?
            MIDIObjectGetStringProperty(source, kMIDIPropertyName, &name)
            if let deviceName = name?.takeRetainedValue() as String? {
                devices.append(deviceName)
            }
            
            // Connect to source
            MIDIPortConnectSource(inputPort, source, nil)
        }
        
        DispatchQueue.main.async {
            self.connectedDevices = devices
        }
    }
    
    private func handleMIDIPackets(_ packetList: UnsafePointer<MIDIPacketList>) {
        let packets = packetList.pointee
        var packet = packets.packet
        
        for _ in 0..<packets.numPackets {
            let data = Mirror(reflecting: packet.data).children
            let bytes = data.map { $0.value as! UInt8 }
            
            // Parse MIDI message
            if bytes.count >= 3 {
                let status = bytes[0]
                let data1 = bytes[1]
                let data2 = bytes[2]
                
                // Check for Control Change (0xB0-0xBF)
                if (status & 0xF0) == 0xB0 {
                    let controller = Int(data1)
                    let value = Int(data2)
                    
                    DispatchQueue.main.async {
                        self.lastControlValue = (controller, value)
                        self.onControlChange?(controller, value)
                    }
                }
            }
            
            packet = MIDIPacketNext(&packet).pointee
        }
    }
    
    func mapController(_ controller: Int, to parameter: VisualizationParameter, range: ClosedRange<Float> = 0...1) {
        onControlChange = { [weak self] cc, value in
            guard cc == controller else { return }
            
            // Map MIDI value (0-127) to parameter range
            let normalizedValue = Float(value) / 127.0
            let mappedValue = range.lowerBound + (range.upperBound - range.lowerBound) * normalizedValue
            
            // Apply to parameter (would notify visualization)
            print("Controller \(cc): \(parameter) = \(mappedValue)")
        }
    }
    
    deinit {
        if inputPort != 0 {
            MIDIPortDispose(inputPort)
        }
        if midiClient != 0 {
            MIDIClientDispose(midiClient)
        }
    }
}

// MARK: - Visualization Parameters
enum VisualizationParameter {
    case sensitivity
    case colorHue
    case saturation
    case brightness
    case blurAmount
    case particleCount
    case speed
}
