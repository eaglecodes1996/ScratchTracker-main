//
//  WatchDetectionService.swift
//  ScratchTracker WatchKit Extension
//
//  watchOS-specific detection service optimized for battery life
//

import Foundation
import CoreMotion
import WatchKit
import Combine

class WatchDetectionService: ObservableObject {
    static let shared = WatchDetectionService()
    
    @Published var isMonitoring = false
    @Published var lastDetectionTime: Date?
    
    private let dataStore = WatchDataStore.shared
    private var motionManager: CMMotionManager?
    private var windowBuffer = WindowBuffer.shared
    private let patternFilter = MotionPatternFilter.shared
    private let featureExtractor = FeatureExtractor.shared
    private let mlModelManager = CoreMLModelManager.shared
    
    // Battery-optimized processing queue
    private var processingQueue = DispatchQueue(label: "com.scratchtracker.watch.processing", qos: .utility)
    private var lastWindowProcessTime: Date?
    
    // Watch-specific: Lower processing frequency to save battery
    private let watchProcessingInterval: TimeInterval = 1.0  // Process every 1 second (vs 0.5s on iPhone)
    
    private init() {}
    
    // MARK: - Start/Stop Monitoring
    
    func startMonitoring() {
        guard !isMonitoring else { return }
        
        isMonitoring = true
        print("⌚ Watch: Scratch detection started")
        
        setupCoreMotion()
    }
    
    func stopMonitoring() {
        guard isMonitoring else { return }
        
        isMonitoring = false
        motionManager?.stopAccelerometerUpdates()
        motionManager?.stopGyroUpdates()
        motionManager = nil
        
        print("⌚ Watch: Scratch detection stopped")
    }
    
    // MARK: - Core Motion Setup (watchOS)
    
    private func setupCoreMotion() {
        motionManager = CMMotionManager()
        
        guard let motionManager = motionManager else { return }
        
        // Watch-optimized: Slightly lower sampling for battery (still 50 Hz but process less frequently)
        motionManager.accelerometerUpdateInterval = 1.0 / 50.0
        motionManager.gyroUpdateInterval = 1.0 / 50.0
        
        // Use background queue for watch (battery optimization)
        let queue = OperationQueue()
        queue.maxConcurrentOperationCount = 1
        queue.qualityOfService = .utility  // Lower priority to save battery
        
        // Start accelerometer
        if motionManager.isAccelerometerAvailable {
            motionManager.startAccelerometerUpdates(to: queue) { [weak self] data, error in
                guard let self = self, let data = data else { return }
                let timestamp = Date()
                self.windowBuffer.addAccelerometerData(data, timestamp: timestamp)
                self.processWindowIfReady()
            }
        }
        
        // Start gyroscope
        if motionManager.isGyroAvailable {
            motionManager.startGyroUpdates(to: queue) { [weak self] data, error in
                guard let self = self, let data = data else { return }
                let timestamp = Date()
                self.windowBuffer.addGyroData(data, timestamp: timestamp)
                self.processWindowIfReady()
            }
        }
    }
    
    // MARK: - Window Processing (Battery-Optimized)
    
    private func processWindowIfReady() {
        // Watch: Process less frequently to save battery
        let now = Date()
        if let lastTime = lastWindowProcessTime,
           now.timeIntervalSince(lastTime) < watchProcessingInterval {
            return
        }
        
        lastWindowProcessTime = now
        
        guard let window = windowBuffer.extractWindow(endingAt: now) else {
            return
        }
        
        guard window.isValid else {
            return
        }
        
        // Apply rule-based filtering first (battery-efficient)
        guard patternFilter.passesRuleBasedFilters(
            accData: window.accData,
            gyroData: window.gyroData
        ) else {
            return  // Filtered out - save battery by not running ML
        }
        
        // Extract features
        let features = featureExtractor.extractFeatures(
            accData: window.accData,
            gyroData: window.gyroData
        )
        
        // Run detection
        detectScratchFromFeatures(features, window: window)
    }
    
    private func detectScratchFromFeatures(_ features: [Double], window: SensorWindow) {
        // Run Core ML inference if model is available
        if mlModelManager.hasScratchModel {
            let (isScratch, confidence) = mlModelManager.detectScratch(features: features)
            
            guard isScratch && confidence > 0.7 else {
                return
            }
            
            let intensity = mlModelManager.classifyIntensity(features: features)
            
            let event = ScratchEvent(
                intensity: intensity,
                time: window.startTime,
                duration: window.duration
            )
            
            DispatchQueue.main.async {
                self.dataStore.addEvent(event)
                self.lastDetectionTime = Date()
                print("⌚ Watch: Scratch detected - \(intensity.rawValue)")
            }
        } else {
            // Fallback heuristic
            let accRMS = features.count > 0 ? features[0] : 0.0
            let accVariance = features.count > 1 ? features[1] : 0.0
            
            if accRMS > 0.2 && accVariance > 0.02 {
                let intensity: EventIntensity = accRMS > 0.5 ? .high : (accRMS > 0.3 ? .mild : .localized)
                
                let event = ScratchEvent(
                    intensity: intensity,
                    time: window.startTime,
                    duration: window.duration
                )
                
                DispatchQueue.main.async {
                    self.dataStore.addEvent(event)
                    self.lastDetectionTime = Date()
                    print("⌚ Watch: Scratch detected (heuristic)")
                }
            }
        }
    }
}




