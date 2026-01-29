#!/bin/bash

# Start ScratchTracker Backend Server

cd "$(dirname "$0")"

echo "Starting ScratchTracker Backend Server..."
echo "Server binding to 0.0.0.0:8000 (supports both IPv4 and IPv6)"
echo "Available at:"
echo "  - IPv4: http://127.0.0.1:8000"
echo "  - IPv6: http://[::1]:8000"
echo "  - Local network: http://$(ifconfig | grep "inet " | grep -v 127.0.0.1 | awk '{print $2}' | head -1):8000"
echo "API documentation at http://localhost:8000/docs"
echo ""
echo "Press Ctrl+C to stop the server"
echo ""

# Bind to 0.0.0.0 to accept connections on both IPv4 and IPv6
# This prevents iOS Simulator connection errors (ECONNREFUSED on ::1)
python3 -m uvicorn main:app --reload --host 0.0.0.0 --port 8000

