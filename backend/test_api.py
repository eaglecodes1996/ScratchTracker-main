"""
Quick test script to verify API is working
"""

import requests
import json
from datetime import datetime

BASE_URL = "http://localhost:8000/api/v1"

def test_health():
    """Test health endpoint"""
    print("Testing health endpoint...")
    response = requests.get("http://localhost:8000/health")
    print(f"Status: {response.status_code}")
    print(f"Response: {response.json()}")
    print()

def test_auth():
    """Test device authentication"""
    print("Testing device authentication...")
    device_id = "test-device-123"
    response = requests.post(
        f"{BASE_URL}/auth/device",
        json={"device_id": device_id}
    )
    print(f"Status: {response.status_code}")
    print(f"Response: {response.json()}")
    print()
    return device_id

def test_export(device_id):
    """Test event export"""
    print("Testing event export...")
    events = [
        {
            "id": "event-1",
            "intensity": "high",
            "timestamp": datetime.utcnow().isoformat(),
            "duration": 12.5,
            "confidence": 0.95
        },
        {
            "id": "event-2",
            "intensity": "mild",
            "timestamp": datetime.utcnow().isoformat(),
            "duration": 4.2,
            "confidence": 0.78
        }
    ]
    
    response = requests.post(
        f"{BASE_URL}/export",
        json={
            "device_id": device_id,
            "events": events,
            "app_version": "1.0.0"
        }
    )
    print(f"Status: {response.status_code}")
    print(f"Response: {response.json()}")
    print()

def test_events(device_id):
    """Test getting events"""
    print("Testing get events...")
    response = requests.get(
        f"{BASE_URL}/events",
        params={"device_id": device_id}
    )
    print(f"Status: {response.status_code}")
    print(f"Response: {response.json()}")
    print()

def test_stats(device_id):
    """Test getting statistics"""
    print("Testing get stats...")
    response = requests.get(
        f"{BASE_URL}/stats",
        params={"device_id": device_id, "days": 7}
    )
    print(f"Status: {response.status_code}")
    print(f"Response: {response.json()}")
    print()

if __name__ == "__main__":
    print("=" * 50)
    print("ScratchTracker API Test")
    print("=" * 50)
    print()
    
    try:
        test_health()
        device_id = test_auth()
        test_export(device_id)
        test_events(device_id)
        test_stats(device_id)
        
        print("=" * 50)
        print("All tests completed!")
        print("=" * 50)
    except requests.exceptions.ConnectionError:
        print("ERROR: Could not connect to server.")
        print("Make sure the server is running:")
        print("  cd backend && python3 -m uvicorn main:app --reload")
    except Exception as e:
        print(f"ERROR: {e}")




