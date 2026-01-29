"""
Data export router
"""

from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session
from datetime import datetime
from typing import List

from app.database import get_db
from app.models import User, ScratchEvent
from app.schemas import ExportRequest, ExportResponse, ScratchEventExport

router = APIRouter()


@router.post("/export", response_model=ExportResponse)
async def export_events(
    request: ExportRequest,
    db: Session = Depends(get_db)
):
    """
    Export scratch events from iOS app to backend
    Creates user if device_id doesn't exist
    """
    # Find or create user
    user = db.query(User).filter(User.device_id == request.device_id).first()
    
    if not user:
        user = User(device_id=request.device_id)
        db.add(user)
        db.commit()
        db.refresh(user)
    
    # Import events
    imported_count = 0
    for event_data in request.events:
        # Check if event already exists (by id or timestamp)
        existing = db.query(ScratchEvent).filter(
            ScratchEvent.user_id == user.id,
            ScratchEvent.timestamp == event_data.timestamp
        ).first()
        
        if not existing:
            event = ScratchEvent(
                user_id=user.id,
                intensity=event_data.intensity,
                timestamp=event_data.timestamp,
                duration=event_data.duration,
                confidence=event_data.confidence,
                exported_at=datetime.utcnow()
            )
            db.add(event)
            imported_count += 1
    
    db.commit()
    
    return ExportResponse(
        success=True,
        events_exported=imported_count,
        message=f"Successfully exported {imported_count} events"
    )

