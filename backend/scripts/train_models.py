#!/usr/bin/env python3
"""
Train Core ML models for scratch detection
Run this script to generate scratch_classifier.mlmodel and intensity_classifier.mlmodel
"""

import sys
import os
from pathlib import Path

# Add parent directory to path
sys.path.insert(0, str(Path(__file__).parent.parent))

import numpy as np
import pandas as pd
from sklearn.ensemble import RandomForestClassifier
from sklearn.model_selection import train_test_split
from sklearn.metrics import accuracy_score, classification_report
import coremltools as ct

from app.services.model_training import ScratchModelTrainer
from app.core.config import settings


def generate_synthetic_data(n_samples=1000, n_features=15):
    """
    Generate synthetic training data for demonstration
    In production, replace this with real labeled data from:
    - Reference datasets (Multimodal Scratch Intensity Ring Dataset)
    - User-collected data
    - Clinical studies
    """
    print("📊 Generating synthetic training data...")
    print("⚠️  Note: Replace with real labeled data for production models")
    
    np.random.seed(42)
    
    # Generate features (matching FeatureExtractor output)
    # Features: [acc_rms_x, acc_rms_y, acc_rms_z, acc_var_x, ..., gyro_rms_x, ...]
    X = np.random.randn(n_samples, n_features)
    
    # Add some structure to make it learnable
    # Scratch patterns: higher variance, specific frequency ranges
    scratch_indices = np.random.choice(n_samples, size=n_samples // 2, replace=False)
    X[scratch_indices, 3:6] += 0.5  # Higher variance for scratch
    X[scratch_indices, 6:9] += 0.3  # More zero-crossings
    
    # Binary labels (scratch vs non-scratch)
    y_binary = np.zeros(n_samples)
    y_binary[scratch_indices] = 1
    
    # Intensity labels (0=localized, 1=mild, 2=high)
    y_intensity = np.zeros(n_samples, dtype=int)
    y_intensity[scratch_indices] = np.random.choice([0, 1, 2], size=len(scratch_indices), p=[0.4, 0.4, 0.2])
    
    return X, y_binary, y_intensity


def load_real_data(data_path):
    """
    Load real training data from CSV or other formats
    Expected format:
    - CSV with columns: acc_x, acc_y, acc_z, gyro_x, gyro_y, gyro_z, label, intensity
    - Or pre-extracted features with labels
    """
    if not os.path.exists(data_path):
        return None
    
    print(f"📂 Loading data from {data_path}")
    
    # Try CSV format
    if data_path.endswith('.csv'):
        df = pd.read_csv(data_path)
        # Extract features using trainer
        trainer = ScratchModelTrainer()
        # Process raw IMU data to features
        # (Implementation depends on your data format)
        return None  # Placeholder
    
    return None


def main():
    """Main training script"""
    print("=" * 60)
    print("Scratch Detection Model Training")
    print("=" * 60)
    
    trainer = ScratchModelTrainer()
    
    # Check for real data first
    data_path = settings.MODEL_TRAINING_DATA_PATH
    X, y_binary, y_intensity = None, None, None
    
    if os.path.exists(data_path):
        print(f"📂 Found data directory: {data_path}")
        # Try to load real data
        # X, y_binary, y_intensity = load_real_data(data_path)
        pass
    
    # If no real data, generate synthetic data
    if X is None:
        print("⚠️  No real training data found. Using synthetic data for demonstration.")
        print("   For production, collect real labeled data from:")
        print("   - Reference datasets (Zenodo DOI: 10.5281/zenodo.8195949)")
        print("   - User-collected sessions")
        print("   - Clinical studies")
        print()
        X, y_binary, y_intensity = generate_synthetic_data(n_samples=2000)
    
    # Train binary classifier (scratch vs non-scratch)
    print("\n" + "=" * 60)
    print("Training Binary Classifier (Scratch vs Non-Scratch)")
    print("=" * 60)
    binary_result = trainer.train_binary_classifier(X, y_binary, "scratch_classifier")
    
    # Train intensity classifier (high, mild, localized)
    print("\n" + "=" * 60)
    print("Training Intensity Classifier")
    print("=" * 60)
    intensity_result = trainer.train_intensity_classifier(X, y_intensity, "intensity_classifier")
    
    # Summary
    print("\n" + "=" * 60)
    print("Training Complete!")
    print("=" * 60)
    print(f"✅ Binary Classifier Accuracy: {binary_result['accuracy']:.4f}")
    print(f"✅ Intensity Classifier Accuracy: {intensity_result['accuracy']:.4f}")
    print(f"\n📦 Models saved to: {trainer.model_output_path}")
    print(f"   - {binary_result['model_path']}")
    print(f"   - {intensity_result['model_path']}")
    print("\n📱 Next Steps:")
    print("   1. Copy .mlmodel files to Xcode project")
    print("   2. Add to app target in 'Copy Bundle Resources'")
    print("   3. Rebuild app - models will auto-compile to .mlmodelc")
    print("=" * 60)


if __name__ == "__main__":
    main()




