//
//  MetalRenderer.swift
//  MetalMusicVisualizer
//
//  Copyright © 2026 Metal Music Visualizer. All rights reserved.
//  Licensed under the Apache License, Version 2.0

import Foundation
import Metal
import MetalKit

class MetalRenderer: NSObject, MTKViewDelegate {
    var device: MTLDevice!
    var commandQueue: MTLCommandQueue!
    var pipelineState: MTLRenderPipelineState!
    var vertexBuffer: MTLBuffer!
    
    var frequencyData: [Float] = Array(repeating: 0, count: 512)
    var visualizationMode: VisualizationMode = .spectrum
    var colorScheme: VisualizerColorScheme = .rainbow
    var sensitivity: Float = 1.0
    
    private var time: Float = 0
    
    init?(metalView: MTKView) {
        guard let device = MTLCreateSystemDefaultDevice() else {
            return nil
        }
        
        self.device = device
        metalView.device = device
        
        guard let commandQueue = device.makeCommandQueue() else {
            return nil
        }
        self.commandQueue = commandQueue
        
        super.init()
        
        setupPipeline(view: metalView)
        setupVertexBuffer()
    }
    
    private func setupPipeline(view: MTKView) {
        guard let library = device.makeDefaultLibrary() else {
            fatalError("Could not load default library")
        }
        
        let vertexFunction = library.makeFunction(name: "vertexShader")
        let fragmentFunction = library.makeFunction(name: "fragmentShader")
        
        let pipelineDescriptor = MTLRenderPipelineDescriptor()
        pipelineDescriptor.vertexFunction = vertexFunction
        pipelineDescriptor.fragmentFunction = fragmentFunction
        pipelineDescriptor.colorAttachments[0].pixelFormat = view.colorPixelFormat
        
        do {
            pipelineState = try device.makeRenderPipelineState(descriptor: pipelineDescriptor)
        } catch {
            fatalError("Failed to create pipeline state: \(error)")
        }
    }
    
    private func setupVertexBuffer() {
        // Create vertex buffer for visualization
        var vertices: [Float] = []
        
        // Generate vertices for spectrum bars (512 bars)
        let barCount = 512
        let barWidth: Float = 2.0 / Float(barCount)
        
        for i in 0..<barCount {
            let x = -1.0 + Float(i) * barWidth
            
            // Two triangles per bar
            vertices.append(contentsOf: [
                x, 0, 0,                    // Bottom left
                x + barWidth, 0, 0,         // Bottom right
                x, 1, 0,                    // Top left
                
                x, 1, 0,                    // Top left
                x + barWidth, 0, 0,         // Bottom right
                x + barWidth, 1, 0          // Top right
            ])
        }
        
        let bufferSize = vertices.count * MemoryLayout<Float>.stride
        vertexBuffer = device.makeBuffer(bytes: vertices, length: bufferSize, options: [])
    }
    
    // MARK: - MTKViewDelegate
    func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {
        // Handle resize
    }
    
    func draw(in view: MTKView) {
        time += 0.016 // ~60fps
        
        guard let commandBuffer = commandQueue.makeCommandBuffer(),
              let renderPassDescriptor = view.currentRenderPassDescriptor,
              let renderEncoder = commandBuffer.makeRenderCommandEncoder(descriptor: renderPassDescriptor) else {
            return
        }
        
        // Clear to black
        renderPassDescriptor.colorAttachments[0].clearColor = MTLClearColor(red: 0, green: 0, blue: 0, alpha: 1)
        renderPassDescriptor.colorAttachments[0].loadAction = .clear
        
        renderEncoder.setRenderPipelineState(pipelineState)
        renderEncoder.setVertexBuffer(vertexBuffer, offset: 0, index: 0)
        
        // Pass frequency data to shader
        var frequencies = frequencyData.map { $0 * sensitivity }
        let frequencyBufferSize = frequencies.count * MemoryLayout<Float>.stride
        renderEncoder.setVertexBytes(&frequencies, length: frequencyBufferSize, index: 1)
        
        // Pass time
        var timeValue = time
        renderEncoder.setFragmentBytes(&timeValue, length: MemoryLayout<Float>.stride, index: 0)
        
        // Pass color scheme
        var colorSchemeValue = colorScheme.rawValue.hash
        renderEncoder.setFragmentBytes(&colorSchemeValue, length: MemoryLayout<Int>.stride, index: 1)
        
        // Draw
        let vertexCount = 512 * 6 // 512 bars, 6 vertices each
        renderEncoder.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: vertexCount)
        
        renderEncoder.endEncoding()
        
        if let drawable = view.currentDrawable {
            commandBuffer.present(drawable)
        }
        
        commandBuffer.commit()
    }
}
