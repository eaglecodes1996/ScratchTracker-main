"""
Authentication router
"""

from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session
from datetime import datetime, timedelta
from typing import Optional
from jose import JWTError, jwt

from app.database import get_db
from app.models import User
from app.schemas import DeviceAuthRequest, AuthResponse
from app.core.config import settings

router = APIRouter()


def create_access_token(data: dict, expires_delta: Optional[timedelta] = None):
    """Create JWT access token"""
    to_encode = data.copy()
    if expires_delta:
        expire = datetime.utcnow() + expires_delta
    else:
        expire = datetime.utcnow() + timedelta(minutes=15)
    to_encode.update({"exp": expire})
    encoded_jwt = jwt.encode(to_encode, settings.SECRET_KEY, algorithm=settings.ALGORITHM)
    return encoded_jwt


@router.post("/auth/device", response_model=AuthResponse)
async def authenticate_device(
    request: DeviceAuthRequest,
    db: Session = Depends(get_db)
):
    """
    Authenticate device and return access token
    Creates user if device_id doesn't exist
    """
    # Find or create user by device_id
    user = db.query(User).filter(User.device_id == request.device_id).first()
    
    if not user:
        # Create new user
        user = User(device_id=request.device_id)
        db.add(user)
        db.commit()
        db.refresh(user)
    
    # Create access token
    access_token_expires = timedelta(minutes=settings.ACCESS_TOKEN_EXPIRE_MINUTES)
    access_token = create_access_token(
        data={"sub": str(user.id), "device_id": user.device_id},
        expires_delta=access_token_expires
    )
    
    return AuthResponse(
        access_token=access_token,
        token_type="bearer",
        user_id=user.id
    )

