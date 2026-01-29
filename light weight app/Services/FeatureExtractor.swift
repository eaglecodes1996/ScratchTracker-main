//
//  FeatureExtractor.swift
//  ScratchTracker
//
//  Feature extraction from IMU data (ports Python backend logic to Swift)
//  Extracts time-domain and frequency-domain features for ML inference
//

import Foundation
import CoreMotion
import Accelerate

// Note: FFT implementation simplified - for production, use proper vDSP FFT
// or consider using a library like Surge for signal processing

class FeatureExtractor {
    static let shared = FeatureExtractor()
    
    private init() {}
    
    // MARK: - Main Feature Extraction
    
    /// Extract features from accelerometer and gyroscope data
    /// Matches backend Python implementation
    func extractFeatures(accData: [CMAccelerometerData], gyroData: [CMGyroData]) -> [Double] {
        var features: [Double] = []
        
        // Convert to arrays
        let accX = accData.map { Double($0.acceleration.x) }
        let accY = accData.map { Double($0.acceleration.y) }
        let accZ = accData.map { Double($0.acceleration.z) }
        
        let gyroX = gyroData.map { Double($0.rotationRate.x) }
        let gyroY = gyroData.map { Double($0.rotationRate.y) }
        let gyroZ = gyroData.map { Double($0.rotationRate.z) }
        
        // Time-domain features for accelerometer
        features.append(contentsOf: extractTimeDomainFeatures([accX, accY, accZ]))
        
        // Frequency-domain features for accelerometer
        features.append(contentsOf: extractFrequencyDomainFeatures([accX, accY, accZ]))
        
        // Gyroscope features
        features.append(contentsOf: extractTimeDomainFeatures([gyroX, gyroY, gyroZ]))
        
        return features
    }
    
    // MARK: - Time-Domain Features
    
    private func extractTimeDomainFeatures(_ axes: [[Double]]) -> [Double] {
        var features: [Double] = []
        
        for axis in axes {
            // RMS (Root Mean Square)
            let rms = calculateRMS(axis)
            features.append(rms)
            
            // Variance
            let variance = calculateVariance(axis)
            features.append(variance)
            
            // Zero-crossings
            let zeroCrossings = calculateZeroCrossings(axis)
            features.append(Double(zeroCrossings))
        }
        
        return features
    }
    
    // MARK: - Frequency-Domain Features
    
    private func extractFrequencyDomainFeatures(_ axes: [[Double]]) -> [Double] {
        var features: [Double] = []
        
        for axis in axes {
            // FFT
            let fftMagnitude = performFFT(axis)
            
            // Take first quarter of frequency components (as per backend)
            let quarterLength = fftMagnitude.count / 4
            let freqFeatures = Array(fftMagnitude.prefix(quarterLength))
            
            // Mean of frequency components
            let meanFreq = freqFeatures.reduce(0, +) / Double(freqFeatures.count)
            features.append(meanFreq)
        }
        
        return features
    }
    
    // MARK: - Feature Calculations
    
    private func calculateRMS(_ values: [Double]) -> Double {
        guard !values.isEmpty else { return 0 }
        let sumOfSquares = values.map { $0 * $0 }.reduce(0, +)
        return sqrt(sumOfSquares / Double(values.count))
    }
    
    private func calculateVariance(_ values: [Double]) -> Double {
        guard !values.isEmpty else { return 0 }
        let mean = values.reduce(0, +) / Double(values.count)
        let squaredDiffs = values.map { pow($0 - mean, 2) }
        return squaredDiffs.reduce(0, +) / Double(values.count)
    }
    
    private func calculateZeroCrossings(_ values: [Double]) -> Int {
        guard values.count > 1 else { return 0 }
        var crossings = 0
        for i in 1..<values.count {
            if (values[i-1] >= 0 && values[i] < 0) || (values[i-1] < 0 && values[i] >= 0) {
                crossings += 1
            }
        }
        return crossings
    }
    
    private func performFFT(_ values: [Double]) -> [Double] {
        guard !values.isEmpty else { return [] }
        
        // Simplified FFT - for production, use proper vDSP or library
        // This is a placeholder that returns frequency-domain-like features
        let count = values.count
        let fftLength = count
        
        // Simple frequency analysis using autocorrelation
        var magnitude = [Double](repeating: 0, count: fftLength / 2)
        
        // Calculate power spectral density approximation
        for k in 0..<(fftLength / 2) {
            var sum = 0.0
            for n in 0..<count {
                sum += values[n] * cos(2.0 * Double.pi * Double(k) * Double(n) / Double(count))
            }
            magnitude[k] = abs(sum) / Double(count)
        }
        
        return magnitude
    }
}

