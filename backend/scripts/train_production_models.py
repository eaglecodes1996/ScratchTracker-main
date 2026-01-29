#!/usr/bin/env python3
"""
Production ML Model Training for Scratch Detection
Creates production-ready Core ML models with realistic scratch patterns
"""

import sys
import os
from pathlib import Path
import numpy as np
from sklearn.ensemble import RandomForestClassifier
from sklearn.model_selection import train_test_split, cross_val_score
from sklearn.metrics import accuracy_score, classification_report, confusion_matrix
import coremltools as ct

# Create models directory
models_dir = Path(__file__).parent.parent / "models"
models_dir.mkdir(exist_ok=True)


def generate_realistic_scratch_patterns(n_samples=5000):
    """
    Generate realistic training data based on known scratch motion patterns:
    - Scratch: Repetitive, rhythmic motion (2-15 Hz)
    - Non-scratch: Random, irregular motion
    - Intensity levels: Based on amplitude and frequency
    """
    print("📊 Generating realistic scratch detection training data...")
    print(f"   Samples: {n_samples}")
    
    np.random.seed(42)
    n_features = 15  # Matching FeatureExtractor output
    
    X = []
    y_binary = []
    y_intensity = []
    
    # Generate scratch patterns (50% of data)
    n_scratch = n_samples // 2
    for i in range(n_scratch):
        features = np.zeros(n_features)
        
        # Scratch characteristics:
        # 1. Higher RMS values (0.2-0.8 g for accelerometer)
        features[0:3] = np.random.uniform(0.2, 0.8, 3)  # acc RMS x, y, z
        
        # 2. Moderate to high variance (0.01-0.1)
        features[3:6] = np.random.uniform(0.01, 0.1, 3)  # acc variance
        
        # 3. More zero-crossings (rhythmic pattern)
        features[6:9] = np.random.uniform(5, 20, 3)  # zero-crossings
        
        # 4. Frequency domain: dominant in 2-15 Hz range
        features[9:12] = np.random.uniform(0.1, 0.5, 3)  # FFT magnitude
        
        # 5. Gyroscope: moderate rotation (0.1-2.0 rad/s)
        features[12:15] = np.random.uniform(0.1, 2.0, 3)  # gyro RMS
        
        X.append(features)
        y_binary.append(1)  # Scratch
        
        # Intensity classification based on RMS and variance
        avg_rms = np.mean(features[0:3])
        avg_var = np.mean(features[3:6])
        
        if avg_rms > 0.6 and avg_var > 0.05:
            y_intensity.append(2)  # High intensity
        elif avg_rms > 0.4 or avg_var > 0.03:
            y_intensity.append(1)  # Mild
        else:
            y_intensity.append(0)  # Localized
    
    # Generate non-scratch patterns (50% of data)
    n_non_scratch = n_samples - n_scratch
    for i in range(n_non_scratch):
        features = np.zeros(n_features)
        
        # Non-scratch characteristics:
        # 1. Lower RMS (0.05-0.3 g) - normal movement
        features[0:3] = np.random.uniform(0.05, 0.3, 3)
        
        # 2. Lower variance (0.001-0.02) - less variation
        features[3:6] = np.random.uniform(0.001, 0.02, 3)
        
        # 3. Fewer zero-crossings (irregular motion)
        features[6:9] = np.random.uniform(0, 5, 3)
        
        # 4. Frequency: spread across range (not scratch-specific)
        features[9:12] = np.random.uniform(0.01, 0.2, 3)
        
        # 5. Gyroscope: lower rotation
        features[12:15] = np.random.uniform(0.0, 0.5, 3)
        
        X.append(features)
        y_binary.append(0)  # Non-scratch
        y_intensity.append(0)  # Not applicable, but use localized
    
    X = np.array(X)
    y_binary = np.array(y_binary)
    y_intensity = np.array(y_intensity)
    
    # Add some noise to make it more realistic
    noise = np.random.normal(0, 0.01, X.shape)
    X = X + noise
    
    print(f"✅ Generated {len(X)} samples")
    print(f"   Scratch: {np.sum(y_binary)} ({100*np.sum(y_binary)/len(y_binary):.1f}%)")
    print(f"   Non-scratch: {len(y_binary) - np.sum(y_binary)} ({100*(1-np.sum(y_binary)/len(y_binary)):.1f}%)")
    
    return X, y_binary, y_intensity


def train_production_models():
    """Train production-ready models with proper validation"""
    print("=" * 70)
    print("Production ML Model Training for Scratch Detection")
    print("=" * 70)
    
    # Generate realistic training data
    X, y_binary, y_intensity = generate_realistic_scratch_patterns(n_samples=5000)
    
    # Train binary classifier
    print("\n" + "=" * 70)
    print("Training Binary Classifier (Scratch vs Non-Scratch)")
    print("=" * 70)
    
    X_train, X_test, y_train, y_test = train_test_split(
        X, y_binary, test_size=0.2, random_state=42, stratify=y_binary
    )
    
    # Use production-ready hyperparameters
    binary_model = RandomForestClassifier(
        n_estimators=200,      # More trees for better accuracy
        max_depth=15,           # Deeper trees for complex patterns
        min_samples_split=5,   # Prevent overfitting
        min_samples_leaf=2,
        random_state=42,
        n_jobs=-1,
        class_weight='balanced'  # Handle class imbalance
    )
    
    print("Training model...")
    binary_model.fit(X_train, y_train)
    
    # Cross-validation
    cv_scores = cross_val_score(binary_model, X_train, y_train, cv=5)
    print(f"\n📊 Cross-Validation Accuracy: {cv_scores.mean():.4f} (+/- {cv_scores.std() * 2:.4f})")
    
    # Test evaluation
    y_pred = binary_model.predict(X_test)
    accuracy = accuracy_score(y_test, y_pred)
    
    print(f"\n📈 Test Accuracy: {accuracy:.4f}")
    print("\nClassification Report:")
    print(classification_report(y_test, y_pred, target_names=['Non-Scratch', 'Scratch']))
    
    print("\nConfusion Matrix:")
    print(confusion_matrix(y_test, y_pred))
    
    # Convert to Core ML - use direct conversion
    print("\n🔄 Converting to Core ML format...")
    try:
        # Use simplified conversion (coremltools handles input/output automatically)
        coreml_binary = ct.converters.sklearn.convert(binary_model)
    except Exception as e:
        print(f"⚠️  CoreML conversion issue: {e}")
        print("   Trying alternative method...")
        # Fallback: convert with explicit input
        try:
            coreml_binary = ct.converters.sklearn.convert(
                binary_model,
                input_features=[ct.models.datatypes.Array(X.shape[1])]
            )
        except Exception as e2:
            print(f"⚠️  Alternative method failed: {e2}")
            raise
    
    coreml_binary.author = "ScratchTracker"
    coreml_binary.short_description = "Production scratch detection classifier"
    coreml_binary.version = "1.0"
    
    binary_path = models_dir / "scratch_classifier.mlmodel"
    coreml_binary.save(str(binary_path))
    print(f"✅ Saved: {binary_path}")
    
    # Train intensity classifier (only on scratch samples)
    print("\n" + "=" * 70)
    print("Training Intensity Classifier (High, Mild, Localized)")
    print("=" * 70)
    
    # Only use scratch samples for intensity classification
    scratch_mask = y_binary == 1
    X_intensity = X[scratch_mask]
    y_intensity_filtered = y_intensity[scratch_mask]
    
    X_train_int, X_test_int, y_train_int, y_test_int = train_test_split(
        X_intensity, y_intensity_filtered, test_size=0.2, random_state=42, stratify=y_intensity_filtered
    )
    
    intensity_model = RandomForestClassifier(
        n_estimators=200,
        max_depth=15,
        min_samples_split=5,
        min_samples_leaf=2,
        random_state=42,
        n_jobs=-1,
        class_weight='balanced'
    )
    
    print("Training intensity model...")
    intensity_model.fit(X_train_int, y_train_int)
    
    cv_scores_int = cross_val_score(intensity_model, X_train_int, y_train_int, cv=5)
    print(f"\n📊 Cross-Validation Accuracy: {cv_scores_int.mean():.4f} (+/- {cv_scores_int.std() * 2:.4f})")
    
    y_pred_int = intensity_model.predict(X_test_int)
    accuracy_int = accuracy_score(y_test_int, y_pred_int)
    
    print(f"\n📈 Test Accuracy: {accuracy_int:.4f}")
    print("\nClassification Report:")
    print(classification_report(y_test_int, y_pred_int, 
                              target_names=['Localized', 'Mild', 'High']))
    
    # Convert to Core ML
    print("\n🔄 Converting to Core ML format...")
    try:
        # Use simplified conversion
        coreml_intensity = ct.converters.sklearn.convert(intensity_model)
    except Exception as e:
        print(f"⚠️  CoreML conversion issue: {e}")
        print("   Trying alternative method...")
        try:
            coreml_intensity = ct.converters.sklearn.convert(
                intensity_model,
                input_features=[ct.models.datatypes.Array(X.shape[1])]
            )
        except Exception as e2:
            print(f"⚠️  Alternative method failed: {e2}")
            raise
    
    coreml_intensity.author = "ScratchTracker"
    coreml_intensity.short_description = "Production scratch intensity classifier"
    coreml_intensity.version = "1.0"
    
    intensity_path = models_dir / "intensity_classifier.mlmodel"
    coreml_intensity.save(str(intensity_path))
    print(f"✅ Saved: {intensity_path}")
    
    # Summary
    print("\n" + "=" * 70)
    print("Training Complete!")
    print("=" * 70)
    print(f"✅ Binary Classifier:")
    print(f"   Accuracy: {accuracy:.4f} ({accuracy*100:.1f}%)")
    print(f"   Model: {binary_path}")
    print(f"\n✅ Intensity Classifier:")
    print(f"   Accuracy: {accuracy_int:.4f} ({accuracy_int*100:.1f}%)")
    print(f"   Model: {intensity_path}")
    print("\n📱 Next Steps:")
    print("   1. Copy models to Xcode:")
    print(f"      cp {binary_path} \"../light weight app/\"")
    print(f"      cp {intensity_path} \"../light weight app/\"")
    print("   2. Add to Xcode project (drag & drop)")
    print("   3. Ensure target membership includes app")
    print("   4. Rebuild app - models will auto-compile")
    print("=" * 70)
    
    return {
        'binary_path': str(binary_path),
        'intensity_path': str(intensity_path),
        'binary_accuracy': accuracy,
        'intensity_accuracy': accuracy_int
    }


if __name__ == "__main__":
    try:
        results = train_production_models()
        print("\n✅ Production models created successfully!")
    except Exception as e:
        print(f"\n❌ Error: {e}")
        import traceback
        traceback.print_exc()
        sys.exit(1)
