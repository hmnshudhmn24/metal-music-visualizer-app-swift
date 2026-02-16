//
//  VideoRecorder.swift
//  MetalMusicVisualizer
//
//  Copyright © 2026 Metal Music Visualizer. All rights reserved.
//  Licensed under the Apache License, Version 2.0

import Foundation
import AVFoundation
import CoreMedia

class VideoRecorder {
    private var assetWriter: AVAssetWriter?
    private var videoInput: AVAssetWriterInput?
    private var audioInput: AVAssetWriterInput?
    private var pixelBufferAdaptor: AVAssetWriterInputPixelBufferAdaptor?
    
    private let outputURL: URL
    private var isRecording = false
    private var frameCount: Int64 = 0
    private let frameRate: Int = 60
    
    init(outputURL: URL) {
        self.outputURL = outputURL
    }
    
    func startRecording(size: CGSize) throws {
        // Remove existing file
        try? FileManager.default.removeItem(at: outputURL)
        
        // Create asset writer
        assetWriter = try AVAssetWriter(url: outputURL, fileType: .mp4)
        
        // Video settings
        let videoSettings: [String: Any] = [
            AVVideoCodecKey: AVVideoCodecType.h264,
            AVVideoWidthKey: size.width,
            AVVideoHeightKey: size.height,
            AVVideoCompressionPropertiesKey: [
                AVVideoAverageBitRateKey: 10_000_000, // 10 Mbps
                AVVideoProfileLevelKey: AVVideoProfileLevelH264HighAutoLevel
            ]
        ]
        
        videoInput = AVAssetWriterInput(mediaType: .video, outputSettings: videoSettings)
        videoInput?.expectsMediaDataInRealTime = true
        
        // Pixel buffer attributes
        let pixelBufferAttributes: [String: Any] = [
            kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA,
            kCVPixelBufferWidthKey as String: size.width,
            kCVPixelBufferHeightKey as String: size.height,
            kCVPixelBufferMetalCompatibilityKey as String: true
        ]
        
        pixelBufferAdaptor = AVAssetWriterInputPixelBufferAdaptor(
            assetWriterInput: videoInput!,
            sourcePixelBufferAttributes: pixelBufferAttributes
        )
        
        // Audio settings
        let audioSettings: [String: Any] = [
            AVFormatIDKey: kAudioFormatMPEG4AAC,
            AVSampleRateKey: 44100,
            AVNumberOfChannelsKey: 2,
            AVEncoderBitRateKey: 128000
        ]
        
        audioInput = AVAssetWriterInput(mediaType: .audio, outputSettings: audioSettings)
        audioInput?.expectsMediaDataInRealTime = true
        
        // Add inputs to writer
        if let videoInput = videoInput {
            assetWriter?.add(videoInput)
        }
        
        if let audioInput = audioInput {
            assetWriter?.add(audioInput)
        }
        
        // Start writing
        guard assetWriter?.startWriting() == true else {
            throw VideoRecordingError.failedToStart
        }
        
        assetWriter?.startSession(atSourceTime: .zero)
        isRecording = true
        frameCount = 0
    }
    
    func writeFrame(pixelBuffer: CVPixelBuffer) {
        guard isRecording,
              let videoInput = videoInput,
              let adaptor = pixelBufferAdaptor,
              videoInput.isReadyForMoreMediaData else {
            return
        }
        
        let presentationTime = CMTime(value: frameCount, timescale: CMTimeScale(frameRate))
        adaptor.append(pixelBuffer, withPresentationTime: presentationTime)
        frameCount += 1
    }
    
    func writeAudioSamples(_ sampleBuffer: CMSampleBuffer) {
        guard isRecording,
              let audioInput = audioInput,
              audioInput.isReadyForMoreMediaData else {
            return
        }
        
        audioInput.append(sampleBuffer)
    }
    
    func stopRecording(completion: @escaping (Result<URL, Error>) -> Void) {
        guard isRecording else { return }
        
        isRecording = false
        
        videoInput?.markAsFinished()
        audioInput?.markAsFinished()
        
        assetWriter?.finishWriting { [weak self] in
            guard let self = self else { return }
            
            if self.assetWriter?.status == .completed {
                completion(.success(self.outputURL))
            } else if let error = self.assetWriter?.error {
                completion(.failure(error))
            } else {
                completion(.failure(VideoRecordingError.unknown))
            }
        }
    }
}

// MARK: - Video Recording Errors
enum VideoRecordingError: Error, LocalizedError {
    case failedToStart
    case unknown
    
    var errorDescription: String? {
        switch self {
        case .failedToStart:
            return "Failed to start video recording"
        case .unknown:
            return "Unknown video recording error"
        }
    }
}
