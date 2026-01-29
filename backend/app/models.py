"""
Database models for ScratchTracker
"""

from sqlalchemy import Column, String, Integer, Float, DateTime, Boolean, Text, ForeignKey
from sqlalchemy.dialects.postgresql import UUID
from sqlalchemy.orm import relationship
from datetime import datetime
import uuid

from app.database import Base


class User(Base):
    """User model"""
    __tablename__ = "users"
    
    id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    device_id = Column(String(255), unique=True, nullable=False, index=True)
    created_at = Column(DateTime, default=datetime.utcnow)
    updated_at = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)
    
    # Relationships
    events = relationship("ScratchEvent", back_populates="user", cascade="all, delete-orphan")
    daily_stats = relationship("DailyStat", back_populates="user", cascade="all, delete-orphan")


class ScratchEvent(Base):
    """Scratch event model"""
    __tablename__ = "scratch_events"
    
    id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    user_id = Column(UUID(as_uuid=True), ForeignKey("users.id"), nullable=False, index=True)
    
    # Event data
    intensity = Column(String(50), nullable=False)  # high, mild, localized
    timestamp = Column(DateTime, nullable=False, index=True)
    duration = Column(Float, nullable=False)  # in seconds
    
    # Optional metadata
    confidence = Column(Float)  # ML model confidence score
    sensor_data_hash = Column(String(64))  # Hash of sensor data (for privacy)
    
    # Export metadata
    exported_at = Column(DateTime)
    created_at = Column(DateTime, default=datetime.utcnow)
    
    # Relationships
    user = relationship("User", back_populates="events")


class DailyStat(Base):
    """Daily statistics aggregation"""
    __tablename__ = "daily_stats"
    
    id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    user_id = Column(UUID(as_uuid=True), ForeignKey("users.id"), nullable=False, index=True)
    
    # Date
    date = Column(DateTime, nullable=False, index=True)
    
    # Statistics
    total_events = Column(Integer, default=0)
    total_duration = Column(Float, default=0.0)  # in seconds
    high_intensity_count = Column(Integer, default=0)
    mild_intensity_count = Column(Integer, default=0)
    localized_count = Column(Integer, default=0)
    
    # Goals
    goal_minutes = Column(Integer, default=60)
    goal_achieved = Column(Boolean, default=False)
    
    created_at = Column(DateTime, default=datetime.utcnow)
    updated_at = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)
    
    # Relationships
    user = relationship("User", back_populates="daily_stats")


class ModelVersion(Base):
    """Core ML model version tracking"""
    __tablename__ = "model_versions"
    
    id = Column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    version = Column(String(50), unique=True, nullable=False)
    model_path = Column(String(255), nullable=False)
    training_date = Column(DateTime, default=datetime.utcnow)
    accuracy = Column(Float)
    sensitivity = Column(Float)
    specificity = Column(Float)
    is_active = Column(Boolean, default=False)
    model_metadata = Column(Text)  # JSON string with training details (renamed from metadata)

