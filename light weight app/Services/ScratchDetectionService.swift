//
//  ScratchDetectionService.swift
//  ScratchTracker
//
//  Service for detecting scratch events (simulated for now, ready for Core Motion integration)
//

import Foundation
import Combine
import CoreMotion

class ScratchDetectionService: ObservableObject {
    static let shared = ScratchDetectionService()
    
    @Published var isMonitoring = false
    @Published var lastDetectionTime: Date?
    
    private let dataStore = DataStore.shared
    private var motionManager: CMMotionManager?
    private var timer: Timer?
    private var cancellables = Set<AnyCancellable>()
    
    private init() {}
    
    // MARK: - Start/Stop Monitoring
    
    func startMonitoring() {
        guard !isMonitoring else { return }
        
        isMonitoring = true
        print("🔵 Scratch detection monitoring started")
        
        // Enable Core Motion for real detection
        setupCoreMotion()
        
        // Also start simulation for testing (can be disabled later)
        #if DEBUG
        startSimulatedDetection()
        #endif
    }
    
    func stopMonitoring() {
        guard isMonitoring else { return }
        
        isMonitoring = false
        timer?.invalidate()
        timer = nil
        motionManager?.stopAccelerometerUpdates()
        motionManager?.stopGyroUpdates()
        
        print("🔴 Scratch detection monitoring stopped")
    }
    
    // MARK: - Simulated Detection (For Testing)
    
    private func startSimulatedDetection() {
        // Simulate scratch events randomly
        timer = Timer.scheduledTimer(withTimeInterval: Double.random(in: 30...120), repeats: true) { [weak self] _ in
            self?.simulateScratchEvent()
            
            // Schedule next detection
            if let self = self, self.isMonitoring {
                self.timer?.invalidate()
                self.startSimulatedDetection()
            }
        }
    }
    
    private func simulateScratchEvent() {
        // Simulate different intensities
        let intensities: [EventIntensity] = [.high, .mild, .localized]
        let intensity = intensities.randomElement() ?? .mild
        
        // Random duration between 2-15 seconds
        let duration = TimeInterval.random(in: 2...15)
        
        let event = ScratchEvent(
            intensity: intensity,
            time: Date(),
            duration: duration
        )
        
        dataStore.addEvent(event)
        lastDetectionTime = Date()
        
        print("📊 Scratch event detected: \(intensity.rawValue) - \(Int(duration))s")
    }
    
    // MARK: - Core Motion Integration
    
    private let windowBuffer = WindowBuffer.shared
    private let patternFilter = MotionPatternFilter.shared
    private let featureExtractor = FeatureExtractor.shared
    private let mlModelManager = CoreMLModelManager.shared
    private lazy var processingQueue: OperationQueue = {
        let queue = OperationQueue()
        queue.maxConcurrentOperationCount = 1
        queue.qualityOfService = .userInitiated
        return queue
    }()
    private var lastWindowProcessTime: Date?
    
    private func setupCoreMotion() {
        motionManager = CMMotionManager()
        
        guard let motionManager = motionManager else { return }
        
        // Configure sampling rate (50 Hz as per requirements)
        motionManager.accelerometerUpdateInterval = 1.0 / 50.0
        motionManager.gyroUpdateInterval = 1.0 / 50.0
        
        // Start accelerometer
        if motionManager.isAccelerometerAvailable {
            motionManager.startAccelerometerUpdates(to: processingQueue) { [weak self] data, error in
                guard let self = self, let data = data else { return }
                let timestamp = Date()
                self.windowBuffer.addAccelerometerData(data, timestamp: timestamp)
                self.processWindowIfReady()
            }
        }
        
        // Start gyroscope
        if motionManager.isGyroAvailable {
            motionManager.startGyroUpdates(to: processingQueue) { [weak self] data, error in
                guard let self = self, let data = data else { return }
                let timestamp = Date()
                self.windowBuffer.addGyroData(data, timestamp: timestamp)
                self.processWindowIfReady()
            }
        }
    }
    
    // MARK: - Window Processing
    
    private func processWindowIfReady() {
        // Process window every 0.5 seconds (50% overlap)
        let now = Date()
        if let lastTime = lastWindowProcessTime,
           now.timeIntervalSince(lastTime) < 0.5 {
            return
        }
        
        lastWindowProcessTime = now
        
        guard let window = windowBuffer.extractWindow(endingAt: now) else {
            return
        }
        
        guard window.isValid else {
            return
        }
        
        // Apply rule-based filtering first
        guard patternFilter.passesRuleBasedFilters(
            accData: window.accData,
            gyroData: window.gyroData
        ) else {
            // Filtered out by rules - not a scratch pattern
            return
        }
        
        // Extract features
        let features = featureExtractor.extractFeatures(
            accData: window.accData,
            gyroData: window.gyroData
        )
        
        // TODO: Run Core ML inference
        // For now, use rule-based detection as fallback
        detectScratchFromFeatures(features, window: window)
    }
    
    private func detectScratchFromFeatures(_ features: [Double], window: SensorWindow) {
        // Run Core ML inference if model is available
        if mlModelManager.hasScratchModel {
            let (isScratch, confidence) = mlModelManager.detectScratch(features: features)
            
            guard isScratch && confidence > 0.7 else {
                return  // Not a scratch or low confidence
            }
            
            // Classify intensity
            let intensity = mlModelManager.classifyIntensity(features: features)
            
            let event = ScratchEvent(
                intensity: intensity,
                time: window.startTime,
                duration: window.duration
            )
            
            DispatchQueue.main.async {
                self.dataStore.addEvent(event)
                self.lastDetectionTime = Date()
                print("📊 Scratch detected (ML): \(intensity.rawValue) - confidence: \(String(format: "%.2f", confidence))")
            }
        } else {
            // Fallback: Feature-based heuristic (temporary until ML model is trained)
            let accRMS = features.count > 0 ? features[0] : 0.0
            let accVariance = features.count > 1 ? features[1] : 0.0
            
            // Threshold-based detection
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
                    print("📊 Scratch detected (heuristic): \(intensity.rawValue)")
                }
            }
        }
    }
}

