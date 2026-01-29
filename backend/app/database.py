"""
Database configuration and session management
"""

from sqlalchemy import create_engine
from sqlalchemy.ext.declarative import declarative_base
from sqlalchemy.orm import sessionmaker
from app.core.config import settings
import os

# Use SQLite for development if DATABASE_URL not set or if it's a test
database_url = settings.DATABASE_URL
if database_url.startswith("postgresql://") and "localhost" in database_url:
    # Try to use SQLite as fallback for easier setup
    if not os.getenv("FORCE_POSTGRES"):
        database_url = "sqlite:///./scratchtracker.db"

# Create database engine
engine = create_engine(
    database_url,
    pool_pre_ping=True,
    connect_args={"check_same_thread": False} if "sqlite" in database_url else {}
)

# Create session factory
SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)

# Base class for models
Base = declarative_base()


def get_db():
    """Dependency for getting database session"""
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()


def init_db():
    """Initialize database tables"""
    Base.metadata.create_all(bind=engine)

