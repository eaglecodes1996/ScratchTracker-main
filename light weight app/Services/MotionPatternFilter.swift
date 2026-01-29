//
//  MotionPatternFilter.swift
//  ScratchTracker
//
//  Rule-based motion pattern filtering for scratch detection
//  Pre-filters trivial movements before ML inference
//

import Foundation
import CoreMotion

class MotionPatternFilter {
    // Thresholds (tunable via settings)
    static let shared = MotionPatternFilter()
    
    // Acceleration thresholds (in g)
    var minAccelerationMagnitude: Double = 0.15  // Filter out very small movements
    var maxAccelerationMagnitude: Double = 3.0    // Filter out extreme movements (drops, etc.)
    
    // Gyroscope thresholds (in rad/s)
    var minGyroMagnitude: Double = 0.1
    var maxGyroMagnitude: Double = 10.0
    
    // Variance thresholds
    var minAccVariance: Double = 0.01
    var minGyroVariance: Double = 0.005
    
    // Frequency domain (Hz)
    var scratchFrequencyRange: ClosedRange<Double> = 2.0...15.0  // Typical scratch frequencies
    
    private init() {}
    
    // MARK: - Rule-Based Filtering
    
    /// Apply rule-based filters to determine if motion pattern is worth ML analysis
    /// Returns true if pattern passes all filters (should proceed to ML)
    func passesRuleBasedFilters(accData: [CMAccelerometerData], gyroData: [CMGyroData]) -> Bool {
        guard !accData.isEmpty, !gyroData.isEmpty else { return false }
        
        // Filter 1: Acceleration magnitude check
        if !checkAccelerationMagnitude(accData) {
            return false
        }
        
        // Filter 2: Gyroscope magnitude check
        if !checkGyroscopeMagnitude(gyroData) {
            return false
        }
        
        // Filter 3: Variance check (movement must have sufficient variation)
        if !checkVariance(accData: accData, gyroData: gyroData) {
            return false
        }
        
        // Filter 4: Frequency domain check (optional, more expensive)
        // if !checkFrequencyDomain(accData) {
        //     return false
        // }
        
        return true
    }
    
    // MARK: - Individual Filter Checks
    
    private func checkAccelerationMagnitude(_ accData: [CMAccelerometerData]) -> Bool {
        var magnitudes: [Double] = []
        
        for data in accData {
            let magnitude = sqrt(
                data.acceleration.x * data.acceleration.x +
                data.acceleration.y * data.acceleration.y +
                data.acceleration.z * data.acceleration.z
            )
            magnitudes.append(magnitude)
        }
        
        let avgMagnitude = magnitudes.reduce(0, +) / Double(magnitudes.count)
        let maxMagnitude = magnitudes.max() ?? 0
        
        // Must be above minimum (actual movement) and below maximum (not a drop/shock)
        return avgMagnitude >= minAccelerationMagnitude && maxMagnitude <= maxAccelerationMagnitude
    }
    
    private func checkGyroscopeMagnitude(_ gyroData: [CMGyroData]) -> Bool {
        var magnitudes: [Double] = []
        
        for data in gyroData {
            let magnitude = sqrt(
                data.rotationRate.x * data.rotationRate.x +
                data.rotationRate.y * data.rotationRate.y +
                data.rotationRate.z * data.rotationRate.z
            )
            magnitudes.append(magnitude)
        }
        
        let avgMagnitude = magnitudes.reduce(0, +) / Double(magnitudes.count)
        let maxMagnitude = magnitudes.max() ?? 0
        
        return avgMagnitude >= minGyroMagnitude && maxMagnitude <= maxGyroMagnitude
    }
    
    private func checkVariance(accData: [CMAccelerometerData], gyroData: [CMGyroData]) -> Bool {
        // Calculate variance for each axis
        let accX = accData.map { $0.acceleration.x }
        let accY = accData.map { $0.acceleration.y }
        let accZ = accData.map { $0.acceleration.z }
        
        let accVariance = (variance(accX) + variance(accY) + variance(accZ)) / 3.0
        
        let gyroX = gyroData.map { $0.rotationRate.x }
        let gyroY = gyroData.map { $0.rotationRate.y }
        let gyroZ = gyroData.map { $0.rotationRate.z }
        
        let gyroVariance = (variance(gyroX) + variance(gyroY) + variance(gyroZ)) / 3.0
        
        return accVariance >= minAccVariance && gyroVariance >= minGyroVariance
    }
    
    private func variance(_ values: [Double]) -> Double {
        guard !values.isEmpty else { return 0 }
        let mean = values.reduce(0, +) / Double(values.count)
        let squaredDiffs = values.map { pow($0 - mean, 2) }
        return squaredDiffs.reduce(0, +) / Double(values.count)
    }
    
    // MARK: - Frequency Domain Check (Optional)
    
    private func checkFrequencyDomain(_ accData: [CMAccelerometerData]) -> Bool {
        // FFT-based frequency analysis
        // Check if dominant frequencies are in scratch range
        // This is more computationally expensive, use sparingly
        // TODO: Implement FFT analysis
        return true
    }
}




