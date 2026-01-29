"""
Events router - Get user's scratch events
"""

from fastapi import APIRouter, Depends, Query
from sqlalchemy.orm import Session
from datetime import datetime, timedelta
from typing import Optional

from app.database import get_db
from app.models import ScratchEvent
from app.schemas import ScratchEventResponse, EventListResponse

router = APIRouter()


@router.get("/events", response_model=EventListResponse)
async def get_events(
    device_id: str = Query(..., description="Device ID"),
    start_date: Optional[datetime] = Query(None),
    end_date: Optional[datetime] = Query(None),
    page: int = Query(1, ge=1),
    page_size: int = Query(50, ge=1, le=100),
    db: Session = Depends(get_db)
):
    """
    Get scratch events for a device
    """
    from app.models import User
    
    # Find user
    user = db.query(User).filter(User.device_id == device_id).first()
    if not user:
        return EventListResponse(events=[], total=0, page=page, page_size=page_size)
    
    # Build query
    query = db.query(ScratchEvent).filter(ScratchEvent.user_id == user.id)
    
    if start_date:
        query = query.filter(ScratchEvent.timestamp >= start_date)
    if end_date:
        query = query.filter(ScratchEvent.timestamp <= end_date)
    
    # Get total count
    total = query.count()
    
    # Paginate
    events = query.order_by(ScratchEvent.timestamp.desc()).offset((page - 1) * page_size).limit(page_size).all()
    
    return EventListResponse(
        events=events,
        total=total,
        page=page,
        page_size=page_size
    )

