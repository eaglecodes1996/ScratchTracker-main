"""
Statistics router - Aggregated statistics and analytics
"""

from fastapi import APIRouter, Depends, Query
from sqlalchemy.orm import Session
from sqlalchemy import func
from datetime import datetime, timedelta
from typing import Optional

from app.database import get_db
from app.models import ScratchEvent, DailyStat
from app.schemas import StatsResponse, DailyStatResponse

router = APIRouter()


@router.get("/stats", response_model=StatsResponse)
async def get_stats(
    device_id: str = Query(..., description="Device ID"),
    days: int = Query(7, ge=1, le=365),
    db: Session = Depends(get_db)
):
    """
    Get aggregated statistics for a device
    """
    from app.models import User
    
    # Find user
    user = db.query(User).filter(User.device_id == device_id).first()
    if not user:
        return StatsResponse(
            total_events=0,
            total_duration=0.0,
            average_daily_events=0.0,
            average_daily_duration=0.0,
            high_intensity_percentage=0.0,
            weekly_trend=[]
        )
    
    # Calculate date range
    end_date = datetime.utcnow()
    start_date = end_date - timedelta(days=days)
    
    # Get all events in range
    events = db.query(ScratchEvent).filter(
        ScratchEvent.user_id == user.id,
        ScratchEvent.timestamp >= start_date,
        ScratchEvent.timestamp <= end_date
    ).all()
    
    # Calculate statistics
    total_events = len(events)
    total_duration = sum(event.duration for event in events)
    high_intensity_count = sum(1 for event in events if event.intensity == "high")
    high_intensity_percentage = (high_intensity_count / total_events * 100) if total_events > 0 else 0.0
    
    # Daily aggregation
    daily_stats_map = {}
    for event in events:
        date_key = event.timestamp.date()
        if date_key not in daily_stats_map:
            daily_stats_map[date_key] = {
                "total_events": 0,
                "total_duration": 0.0,
                "high_intensity_count": 0,
                "mild_intensity_count": 0,
                "localized_count": 0
            }
        
        daily_stats_map[date_key]["total_events"] += 1
        daily_stats_map[date_key]["total_duration"] += event.duration
        
        if event.intensity == "high":
            daily_stats_map[date_key]["high_intensity_count"] += 1
        elif event.intensity == "mild":
            daily_stats_map[date_key]["mild_intensity_count"] += 1
        else:
            daily_stats_map[date_key]["localized_count"] += 1
    
    # Convert to response format
    weekly_trend = []
    for date_key, stats in sorted(daily_stats_map.items()):
        weekly_trend.append(DailyStatResponse(
            date=datetime.combine(date_key, datetime.min.time()),
            total_events=stats["total_events"],
            total_duration=stats["total_duration"],
            high_intensity_count=stats["high_intensity_count"],
            mild_intensity_count=stats["mild_intensity_count"],
            localized_count=stats["localized_count"],
            goal_minutes=60,  # Default goal
            goal_achieved=stats["total_duration"] >= 60 * 60  # 60 minutes in seconds
        ))
    
    average_daily_events = total_events / days if days > 0 else 0.0
    average_daily_duration = total_duration / days if days > 0 else 0.0
    
    return StatsResponse(
        total_events=total_events,
        total_duration=total_duration,
        average_daily_events=average_daily_events,
        average_daily_duration=average_daily_duration,
        high_intensity_percentage=high_intensity_percentage,
        weekly_trend=weekly_trend
    )

