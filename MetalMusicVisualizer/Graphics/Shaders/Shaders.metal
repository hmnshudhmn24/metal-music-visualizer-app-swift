//
//  Shaders.metal
//  MetalMusicVisualizer
//
//  Copyright © 2026 Metal Music Visualizer. All rights reserved.
//  Licensed under the Apache License, Version 2.0

#include <metal_stdlib>
using namespace metal;

struct VertexOut {
    float4 position [[position]];
    float2 texCoord;
    float amplitude;
    float barIndex;
};

// MARK: - Vertex Shader
vertex VertexOut vertexShader(uint vertexID [[vertex_id]],
                               constant float3 *vertices [[buffer(0)]],
                               constant float *frequencies [[buffer(1)]]) {
    VertexOut out;
    
    // Get vertex position
    float3 position = vertices[vertexID];
    
    // Calculate which bar this vertex belongs to (6 vertices per bar)
    int barIndex = vertexID / 6;
    float amplitude = frequencies[barIndex];
    
    // Scale height based on amplitude
    if (position.y > 0.5) {
        position.y = amplitude;
    }
    
    out.position = float4(position, 1.0);
    out.texCoord = float2((position.x + 1.0) * 0.5, position.y);
    out.amplitude = amplitude;
    out.barIndex = float(barIndex) / 512.0;
    
    return out;
}

// MARK: - Fragment Shader
fragment float4 fragmentShader(VertexOut in [[stage_in]],
                                constant float &time [[buffer(0)]],
                                constant int &colorScheme [[buffer(1)]]) {
    float3 color;
    
    // Rainbow color scheme (default)
    float hue = in.barIndex;
    float saturation = 0.8;
    float brightness = in.amplitude;
    
    // Convert HSV to RGB
    float c = brightness * saturation;
    float x = c * (1.0 - abs(fmod(hue * 6.0, 2.0) - 1.0));
    float m = brightness - c;
    
    float3 rgb;
    if (hue < 1.0/6.0) {
        rgb = float3(c, x, 0);
    } else if (hue < 2.0/6.0) {
        rgb = float3(x, c, 0);
    } else if (hue < 3.0/6.0) {
        rgb = float3(0, c, x);
    } else if (hue < 4.0/6.0) {
        rgb = float3(0, x, c);
    } else if (hue < 5.0/6.0) {
        rgb = float3(x, 0, c);
    } else {
        rgb = float3(c, 0, x);
    }
    
    color = rgb + float3(m);
    
    // Add glow effect based on amplitude
    float glow = pow(in.amplitude, 2.0) * 0.5;
    color += float3(glow);
    
    // Apply fade at edges
    float fade = smoothstep(0.0, 0.1, in.texCoord.y) * smoothstep(1.0, 0.9, in.texCoord.y);
    color *= fade;
    
    return float4(color, 1.0);
}

// MARK: - Waveform Shader
vertex VertexOut waveformVertexShader(uint vertexID [[vertex_id]],
                                       constant float3 *vertices [[buffer(0)]],
                                       constant float *waveform [[buffer(1)]]) {
    VertexOut out;
    
    float3 position = vertices[vertexID];
    int sampleIndex = vertexID;
    
    // Modulate Y position by waveform
    if (sampleIndex < 512) {
        position.y = waveform[sampleIndex] * 0.8;
    }
    
    out.position = float4(position, 1.0);
    out.texCoord = float2((position.x + 1.0) * 0.5, (position.y + 1.0) * 0.5);
    out.amplitude = abs(position.y);
    out.barIndex = float(sampleIndex) / 512.0;
    
    return out;
}

// MARK: - Particle Shader
struct Particle {
    float2 position;
    float2 velocity;
    float life;
    float size;
};

kernel void updateParticles(device Particle *particles [[buffer(0)]],
                            constant float *frequencies [[buffer(1)]],
                            constant float &deltaTime [[buffer(2)]],
                            uint id [[thread_position_in_grid]]) {
    Particle particle = particles[id];
    
    // Update position
    particle.position += particle.velocity * deltaTime;
    
    // Apply audio-reactive force
    int freqBin = id % 512;
    float amplitude = frequencies[freqBin];
    float force = amplitude * 0.5;
    
    // Move towards center with audio force
    float2 toCenter = -particle.position;
    float distance = length(toCenter);
    if (distance > 0.01) {
        particle.velocity += normalize(toCenter) * force * deltaTime;
    }
    
    // Damping
    particle.velocity *= 0.98;
    
    // Update life
    particle.life -= deltaTime * 0.5;
    
    // Respawn if dead
    if (particle.life <= 0.0) {
        particle.position = float2(0, 0);
        particle.velocity = float2(
            (float(id % 100) / 50.0 - 1.0) * amplitude,
            (float(id / 100) / 50.0 - 1.0) * amplitude
        );
        particle.life = 1.0;
    }
    
    particles[id] = particle;
}

// MARK: - Circular Spectrum Shader
fragment float4 circularSpectrumShader(VertexOut in [[stage_in]],
                                        constant float &time [[buffer(0)]],
                                        constant float *frequencies [[buffer(1)]]) {
    // Convert to polar coordinates
    float2 center = float2(0.5, 0.5);
    float2 pos = in.texCoord - center;
    float angle = atan2(pos.y, pos.x);
    float radius = length(pos);
    
    // Map angle to frequency bin
    float normalizedAngle = (angle + M_PI_F) / (2.0 * M_PI_F);
    int bin = int(normalizedAngle * 512.0);
    float amplitude = frequencies[bin];
    
    // Create circular bars
    float barRadius = 0.3 + amplitude * 0.4;
    float thickness = 0.05;
    
    float dist = abs(radius - barRadius);
    float alpha = smoothstep(thickness, 0.0, dist);
    
    // Rainbow color based on angle
    float3 color = float3(
        0.5 + 0.5 * cos(normalizedAngle * 6.28 + time),
        0.5 + 0.5 * cos(normalizedAngle * 6.28 + time + 2.0),
        0.5 + 0.5 * cos(normalizedAngle * 6.28 + time + 4.0)
    );
    
    color *= amplitude * 2.0;
    
    return float4(color, alpha);
}
