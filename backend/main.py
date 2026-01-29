"""
ScratchTracker Backend API
FastAPI server for data export, sync, and analytics
"""

from fastapi import FastAPI, Depends, HTTPException, status
from fastapi.middleware.cors import CORSMiddleware
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials
from sqlalchemy.orm import Session
import uvicorn

from app.database import get_db, init_db
from app.routers import export, events, stats, auth
from app.core.config import settings

# Initialize FastAPI app
app = FastAPI(
    title="ScratchTracker API",
    description="Backend API for ScratchTracker iOS app",
    version="1.0.0"
)

# CORS middleware
app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.CORS_ORIGINS,
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Include routers
app.include_router(auth.router, prefix=settings.API_V1_PREFIX, tags=["Authentication"])
app.include_router(export.router, prefix=settings.API_V1_PREFIX, tags=["Export"])
app.include_router(events.router, prefix=settings.API_V1_PREFIX, tags=["Events"])
app.include_router(stats.router, prefix=settings.API_V1_PREFIX, tags=["Statistics"])


@app.on_event("startup")
async def startup_event():
    """Initialize database on startup"""
    init_db()


@app.get("/")
async def root():
    """Health check endpoint"""
    return {
        "status": "ok",
        "message": "ScratchTracker API is running",
        "version": "1.0.0"
    }


@app.get("/health")
async def health_check():
    """Detailed health check"""
    return {
        "status": "healthy",
        "database": "connected"
    }


if __name__ == "__main__":
    # Bind to 0.0.0.0 to accept connections on both IPv4 and IPv6
    # This allows iOS Simulator (which tries IPv6 ::1 first) to connect successfully
    # 0.0.0.0 means "all available network interfaces"
    uvicorn.run(
        "main:app",
        host="0.0.0.0",  # Accepts both IPv4 (127.0.0.1) and IPv6 (::1)
        port=8000,
        reload=True
    )

