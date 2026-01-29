"""
Core ML model training service
Uses reference datasets to train scratch detection models
"""

import numpy as np
import pandas as pd
from sklearn.ensemble import RandomForestClassifier
from sklearn.model_selection import train_test_split
from sklearn.metrics import accuracy_score, classification_report
import coremltools as ct
import pickle
import os
from pathlib import Path

from app.core.config import settings


class ScratchModelTrainer:
    """Train Core ML models for scratch detection"""
    
    def __init__(self):
        self.model_output_path = Path(settings.MODEL_OUTPUT_PATH)
        self.model_output_path.mkdir(exist_ok=True)
    
    def extract_features(self, acc_data, gyro_data=None):
        """
        Extract features from accelerometer and gyroscope data
        Based on reference dataset processing
        """
        features = []
        
        # Time-domain features
        # RMS
        rms = np.sqrt(np.mean(acc_data**2, axis=0))
        features.extend(rms)
        
        # Variance
        variance = np.var(acc_data, axis=0)
        features.extend(variance)
        
        # Zero-crossings
        zero_crossings = np.sum(np.diff(np.sign(acc_data), axis=0) != 0, axis=0)
        features.extend(zero_crossings)
        
        # Frequency-domain features (FFT)
        if len(acc_data) > 1:
            fft_vals = np.fft.fft(acc_data, axis=0)
            fft_magnitude = np.abs(fft_vals)
            # Take first few frequency components
            freq_features = np.mean(fft_magnitude[:len(fft_magnitude)//4], axis=0)
            features.extend(freq_features)
        
        # Gyroscope features if available
        if gyro_data is not None:
            gyro_rms = np.sqrt(np.mean(gyro_data**2, axis=0))
            features.extend(gyro_rms)
            gyro_variance = np.var(gyro_data, axis=0)
            features.extend(gyro_variance)
        
        return np.array(features)
    
    def train_binary_classifier(self, X, y, model_name="scratch_classifier"):
        """
        Train binary classifier (scratch vs non-scratch)
        Returns trained model and metrics
        """
        # Split data
        X_train, X_test, y_train, y_test = train_test_split(
            X, y, test_size=0.2, random_state=42, stratify=y
        )
        
        # Train Random Forest
        model = RandomForestClassifier(
            n_estimators=100,
            max_depth=10,
            random_state=42,
            n_jobs=-1
        )
        model.fit(X_train, y_train)
        
        # Evaluate
        y_pred = model.predict(X_test)
        accuracy = accuracy_score(y_test, y_pred)
        
        print(f"Model Accuracy: {accuracy:.4f}")
        print("\nClassification Report:")
        print(classification_report(y_test, y_pred))
        
        # Convert to Core ML
        coreml_model = ct.converters.sklearn.convert(
            model,
            input_features=[
                ct.models.datatypes.Array(shape=(X.shape[1],))
            ],
            output_features=["scratch_probability"]
        )
        
        # Add metadata
        coreml_model.author = "ScratchTracker"
        coreml_model.short_description = "Scratch detection classifier"
        coreml_model.version = "1.0"
        
        # Save model
        model_path = self.model_output_path / f"{model_name}.mlmodel"
        coreml_model.save(str(model_path))
        
        print(f"Core ML model saved to {model_path}")
        
        return {
            "model": model,
            "coreml_model": coreml_model,
            "accuracy": accuracy,
            "model_path": str(model_path)
        }
    
    def train_intensity_classifier(self, X, y, model_name="intensity_classifier"):
        """
        Train intensity classifier (high, mild, localized)
        """
        # Similar to binary classifier but multi-class
        X_train, X_test, y_train, y_test = train_test_split(
            X, y, test_size=0.2, random_state=42, stratify=y
        )
        
        model = RandomForestClassifier(
            n_estimators=100,
            max_depth=10,
            random_state=42,
            n_jobs=-1
        )
        model.fit(X_train, y_train)
        
        y_pred = model.predict(X_test)
        accuracy = accuracy_score(y_test, y_pred)
        
        print(f"Intensity Model Accuracy: {accuracy:.4f}")
        print("\nClassification Report:")
        print(classification_report(y_test, y_pred))
        
        # Convert to Core ML
        coreml_model = ct.converters.sklearn.convert(
            model,
            input_features=[
                ct.models.datatypes.Array(shape=(X.shape[1],))
            ],
            output_features=["intensity_class"]
        )
        
        coreml_model.author = "ScratchTracker"
        coreml_model.short_description = "Scratch intensity classifier"
        coreml_model.version = "1.0"
        
        model_path = self.model_output_path / f"{model_name}.mlmodel"
        coreml_model.save(str(model_path))
        
        return {
            "model": model,
            "coreml_model": coreml_model,
            "accuracy": accuracy,
            "model_path": str(model_path)
        }




