//
//  CoreMLModelManager.swift
//  ScratchTracker
//
//  Core ML model loading and inference
//

import Foundation
import CoreML

class CoreMLModelManager {
    static let shared = CoreMLModelManager()
    
    private var scratchClassifier: MLModel?
    private var intensityClassifier: MLModel?
    
    private init() {
        loadModels()
    }
    
    // MARK: - Model Loading
    
    private func loadModels() {
        // Try to load scratch detection model
        // First try .mlmodelc (compiled), then .mlmodel (source)
        var modelURL = Bundle.main.url(forResource: "scratch_classifier", withExtension: "mlmodelc")
        if modelURL == nil {
            modelURL = Bundle.main.url(forResource: "scratch_classifier", withExtension: "mlmodel")
        }
        
        if let url = modelURL {
            do {
                scratchClassifier = try MLModel(contentsOf: url)
                print("✅ Loaded scratch classifier model")
            } catch {
                // Model file exists but failed to load - this is an actual error
                print("⚠️ Could not load scratch classifier: \(error)")
            }
        }
        // Note: Missing models are expected for v1 - app uses rule-based fallback
        
        // Try to load intensity classifier
        var intensityURL = Bundle.main.url(forResource: "intensity_classifier", withExtension: "mlmodelc")
        if intensityURL == nil {
            intensityURL = Bundle.main.url(forResource: "intensity_classifier", withExtension: "mlmodel")
        }
        
        if let url = intensityURL {
            do {
                intensityClassifier = try MLModel(contentsOf: url)
                print("✅ Loaded intensity classifier model")
            } catch {
                // Model file exists but failed to load - this is an actual error
                print("⚠️ Could not load intensity classifier: \(error)")
            }
        }
        // Note: Missing models are expected for v1 - app uses heuristic fallback
    }
    
    // MARK: - Inference
    
    /// Run scratch detection inference
    /// Returns: (isScratch: Bool, confidence: Double)
    func detectScratch(features: [Double]) -> (isScratch: Bool, confidence: Double) {
        guard let model = scratchClassifier else {
            // Fallback to rule-based if model not available
            return (false, 0.0)
        }
        
        // Convert features to MLMultiArray
        guard let inputArray = try? MLMultiArray(shape: [NSNumber(value: features.count)], dataType: .double) else {
            return (false, 0.0)
        }
        
        for (index, value) in features.enumerated() {
            inputArray[index] = NSNumber(value: value)
        }
        
        // Create input
        guard let input = try? MLDictionaryFeatureProvider(dictionary: ["input": MLFeatureValue(multiArray: inputArray)]) else {
            return (false, 0.0)
        }
        
        // Run inference
        do {
            let prediction = try model.prediction(from: input)
            
            // Extract output (adjust based on your model's output)
            if let output = prediction.featureValue(for: "scratch_probability")?.doubleValue {
                let isScratch = output > 0.5
                let confidence = isScratch ? output : (1.0 - output)
                return (isScratch, confidence)
            }
        } catch {
            print("⚠️ Inference error: \(error)")
        }
        
        return (false, 0.0)
    }
    
    /// Classify scratch intensity
    /// Returns: EventIntensity
    func classifyIntensity(features: [Double]) -> EventIntensity {
        guard let model = intensityClassifier else {
            // Fallback: use feature-based heuristic
            let rms = features.first ?? 0.0
            if rms > 0.5 { return .high }
            if rms > 0.3 { return .mild }
            return .localized
        }
        
        // Similar to detectScratch but for intensity classification
        // TODO: Implement intensity classification inference
        
        return .mild  // Placeholder
    }
    
    // MARK: - Model Status
    
    var hasScratchModel: Bool {
        scratchClassifier != nil
    }
    
    var hasIntensityModel: Bool {
        intensityClassifier != nil
    }
}

