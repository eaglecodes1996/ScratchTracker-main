//
//  WindowBuffer.swift
//  ScratchTracker
//
//  Sliding window buffer for IMU data processing
//  Implements 1-second windows with overlap for continuous detection
//

import Foundation
import CoreMotion

struct SensorWindow {
    let accData: [CMAccelerometerData]
    let gyroData: [CMGyroData]
    let startTime: Date
    let endTime: Date
    
    var duration: TimeInterval {
        endTime.timeIntervalSince(startTime)
    }
    
    var isValid: Bool {
        accData.count >= 40 && gyroData.count >= 40  // At least 40 samples for 50Hz (0.8 seconds)
    }
}

class WindowBuffer {
    static let shared = WindowBuffer()
    
    // Window configuration
    let windowSize: TimeInterval = 1.0  // 1 second
    let samplingRate: Double = 50.0     // 50 Hz
    let overlapRatio: Double = 0.5       // 50% overlap (0.5 second shift)
    
    private var accBuffer: [(timestamp: Date, data: CMAccelerometerData)] = []
    private var gyroBuffer: [(timestamp: Date, data: CMGyroData)] = []
    
    private let maxBufferSize = 200  // Keep last 4 seconds of data (50 Hz * 4)
    
    private init() {}
    
    // MARK: - Data Collection
    
    func addAccelerometerData(_ data: CMAccelerometerData, timestamp: Date) {
        accBuffer.append((timestamp: timestamp, data: data))
        
        // Keep buffer size manageable
        if accBuffer.count > maxBufferSize {
            accBuffer.removeFirst()
        }
    }
    
    func addGyroData(_ data: CMGyroData, timestamp: Date) {
        gyroBuffer.append((timestamp: timestamp, data: data))
        
        if gyroBuffer.count > maxBufferSize {
            gyroBuffer.removeFirst()
        }
    }
    
    // MARK: - Window Extraction
    
    /// Extract synchronized 1-second window ending at specified time
    func extractWindow(endingAt endTime: Date, tolerance: TimeInterval = 0.02) -> SensorWindow? {
        let startTime = endTime.addingTimeInterval(-windowSize)
        
        // Find synchronized samples within time window
        let accSamples = accBuffer.filter { abs($0.timestamp.timeIntervalSince(startTime)) <= tolerance ||
                                           ($0.timestamp >= startTime && $0.timestamp <= endTime) }
            .sorted { $0.timestamp < $1.timestamp }
            .map { $0.data }
        
        let gyroSamples = gyroBuffer.filter { abs($0.timestamp.timeIntervalSince(startTime)) <= tolerance ||
                                             ($0.timestamp >= startTime && $0.timestamp <= endTime) }
            .sorted { $0.timestamp < $1.timestamp }
            .map { $0.data }
        
        guard !accSamples.isEmpty, !gyroSamples.isEmpty else {
            return nil
        }
        
        // Interpolate to ensure same count (50 samples for 1 second @ 50Hz)
        let targetCount = Int(samplingRate * windowSize)  // 50 samples
        
        let synchronizedAcc = interpolateToCount(accSamples, targetCount: targetCount)
        let synchronizedGyro = interpolateToCount(gyroSamples, targetCount: targetCount)
        
        return SensorWindow(
            accData: synchronizedAcc,
            gyroData: synchronizedGyro,
            startTime: startTime,
            endTime: endTime
        )
    }
    
    /// Get sliding windows with overlap
    func getSlidingWindows(stepSize: TimeInterval? = nil) -> [SensorWindow] {
        let step = stepSize ?? (windowSize * (1.0 - overlapRatio))  // Default 0.5 second steps
        
        guard let latestTime = getLatestTimestamp() else { return [] }
        
        var windows: [SensorWindow] = []
        var currentEnd = latestTime
        
        // Extract windows going backwards
        while let window = extractWindow(endingAt: currentEnd) {
            windows.append(window)
            currentEnd = currentEnd.addingTimeInterval(-step)
            
            // Stop if we've gone back too far (no more data)
            if currentEnd < (getEarliestTimestamp() ?? Date()) {
                break
            }
        }
        
        return windows.reversed()  // Return in chronological order
    }
    
    // MARK: - Buffer Management
    
    func clear() {
        accBuffer.removeAll()
        gyroBuffer.removeAll()
    }
    
    func getLatestTimestamp() -> Date? {
        let accLatest = accBuffer.last?.timestamp
        let gyroLatest = gyroBuffer.last?.timestamp
        
        guard let acc = accLatest, let gyro = gyroLatest else {
            return accLatest ?? gyroLatest
        }
        
        return max(acc, gyro)
    }
    
    func getEarliestTimestamp() -> Date? {
        let accEarliest = accBuffer.first?.timestamp
        let gyroEarliest = gyroBuffer.first?.timestamp
        
        guard let acc = accEarliest, let gyro = gyroEarliest else {
            return accEarliest ?? gyroEarliest
        }
        
        return min(acc, gyro)
    }
    
    // MARK: - Helper Methods
    
    private func interpolateToCount<T>(_ samples: [T], targetCount: Int) -> [T] {
        // Simple interpolation - in production, use proper time-based interpolation
        guard !samples.isEmpty else { return [] }
        
        if samples.count == targetCount {
            return samples
        } else if samples.count > targetCount {
            // Downsample
            let step = Double(samples.count) / Double(targetCount)
            var result: [T] = []
            for i in 0..<targetCount {
                let index = Int(Double(i) * step)
                if index < samples.count {
                    result.append(samples[index])
                }
            }
            return result
        } else {
            // Upsample by repeating last sample
            var result = samples
            while result.count < targetCount {
                result.append(samples.last!)
            }
            return result
        }
    }
}




