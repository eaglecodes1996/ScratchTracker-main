"""
Pydantic schemas for request/response validation
"""

from pydantic import BaseModel, Field
from typing import Optional, List
from datetime import datetime
from uuid import UUID


# Export Schemas
class ScratchEventExport(BaseModel):
    """Scratch event for export"""
    id: str
    intensity: str
    timestamp: datetime
    duration: float
    confidence: Optional[float] = None


class ExportRequest(BaseModel):
    """Request to export scratch events"""
    device_id: str
    events: List[ScratchEventExport]
    app_version: Optional[str] = None


class ExportResponse(BaseModel):
    """Response from export"""
    success: bool
    events_exported: int
    message: str


# Event Schemas
class ScratchEventResponse(BaseModel):
    """Scratch event response"""
    id: UUID
    intensity: str
    timestamp: datetime
    duration: float
    confidence: Optional[float] = None
    
    class Config:
        from_attributes = True


class EventListResponse(BaseModel):
    """List of events response"""
    events: List[ScratchEventResponse]
    total: int
    page: int
    page_size: int


# Statistics Schemas
class DailyStatResponse(BaseModel):
    """Daily statistics response"""
    date: datetime
    total_events: int
    total_duration: float
    high_intensity_count: int
    mild_intensity_count: int
    localized_count: int
    goal_minutes: int
    goal_achieved: bool
    
    class Config:
        from_attributes = True


class StatsResponse(BaseModel):
    """Aggregated statistics response"""
    total_events: int
    total_duration: float
    average_daily_events: float
    average_daily_duration: float
    high_intensity_percentage: float
    weekly_trend: List[DailyStatResponse]


# Auth Schemas
class DeviceAuthRequest(BaseModel):
    """Device authentication request"""
    device_id: str


class AuthResponse(BaseModel):
    """Authentication response"""
    access_token: str
    token_type: str = "bearer"
    user_id: UUID




