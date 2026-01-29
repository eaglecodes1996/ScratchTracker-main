# ScratchTracker

A comprehensive iOS and watchOS application for tracking and analyzing skin scratching behavior using motion sensors and machine learning. The app uses Core Motion to detect scratching patterns in real-time, classifies intensity levels, and provides insights through a modern SwiftUI interface. A Python FastAPI backend enables data export, synchronization, and advanced analytics.

## 1. Project Overview

**ScratchTracker** is a health monitoring application designed to help users track and understand their scratching behavior patterns. The app uses the device's built-in motion sensors (accelerometer and gyroscope) to detect scratching movements, classifies them by intensity using Core ML models, and provides daily statistics and insights.

### Why Swift + Python?

- **Swift (iOS/watchOS)**: Provides native access to Core Motion sensors, Core ML for on-device inference, and seamless integration with Apple's ecosystem. SwiftUI enables a modern, responsive user interface.

- **Python (Backend)**: Powers the FastAPI server for data export, analytics, and ML model training. Python's rich ecosystem (scikit-learn, pandas, coremltools) makes it ideal for training and converting machine learning models that run on-device via Core ML.

## 2. Features

### Core Capabilities

- **Real-time Scratch Detection**: Continuous monitoring using accelerometer and gyroscope data (50 Hz sampling rate)
- **Intensity Classification**: Automatically categorizes events as High Intensity, Mild Irritation, or Localized Scratching
- **Daily Statistics**: Progress tracking with goal-based metrics and comparison to previous days
- **Weekly History**: View historical data and trends over time
- **Insights Dashboard**: Visual analytics and pattern recognition
- **watchOS Companion App**: Track scratching on Apple Watch with automatic iPhone sync
- **Data Export**: Optional backend integration for data export and cloud sync
- **Privacy-First**: All motion data is processed locally on-device; no audio or video recording

### Supported Platforms

- **iOS**: iPhone (iOS 17.0+ recommended)
- **watchOS**: Apple Watch (watchOS 10.0+ recommended)
- **macOS**: Backend server runs on macOS (or any system with Python 3.8+)

## 3. Tech Stack

### Swift (App Layer)

- **Language**: Swift 5.0
- **Framework**: SwiftUI
- **iOS SDK**: iOS 17.0+ (deployment target may vary)
- **watchOS SDK**: watchOS 10.0+
- **Key Frameworks**:
  - `CoreMotion`: Motion sensor data collection
  - `CoreML`: On-device machine learning inference
  - `WatchConnectivity`: iPhone-Watch data synchronization
  - `Combine`: Reactive data flow

### Python (Backend Layer)

- **Python Version**: 3.8+ (3.9+ recommended)
- **Web Framework**: FastAPI 0.104.1
- **ASGI Server**: Uvicorn 0.24.0
- **Database**: 
  - SQLite (default for development)
  - PostgreSQL (production-ready, configurable)
- **ORM**: SQLAlchemy 2.0.23
- **ML Libraries**:
  - `scikit-learn` 1.3.2: Model training
  - `coremltools` 7.2: Core ML model conversion
  - `pandas` 2.1.3: Data processing
  - `numpy` 1.24.3: Numerical operations
- **Authentication**: JWT tokens (python-jose)
- **Other**: pydantic, python-dotenv, alembic

## 4. Project Structure

```
light weight app/
├── light weight app/                    # Main iOS app
│   ├── ContentView.swift                # Main tab navigation
│   ├── Views/                           # SwiftUI views
│   │   ├── DashboardView.swift          # Today's stats and events
│   │   ├── WeeklySummaryView.swift      # Historical data
│   │   ├── InsightsView.swift           # Analytics dashboard
│   │   └── SettingsView.swift           # App settings
│   ├── Services/                        # Business logic layer
│   │   ├── ScratchDetectionService.swift    # Core motion detection
│   │   ├── CoreMLModelManager.swift         # ML model loading/inference
│   │   ├── FeatureExtractor.swift           # Motion feature extraction
│   │   ├── MotionPatternFilter.swift        # Rule-based filtering
│   │   ├── WindowBuffer.swift               # Sensor data buffering
│   │   ├── BackendService.swift             # API client
│   │   ├── APIClient.swift                  # HTTP networking
│   │   ├── NetworkConfig.swift              # Backend URL configuration
│   │   ├── DeviceIDManager.swift            # Device identification
│   │   └── iPhoneWatchSync.swift            # Watch connectivity
│   ├── Models/                          # Data models
│   │   ├── ScratchEvent.swift           # Event data structure
│   │   └── DataStore.swift              # Local persistence
│   ├── Components/                      # Reusable UI components
│   │   └── ProgressRing.swift           # Circular progress indicator
│   ├── Theme/                           # App styling
│   │   └── AppColors.swift              # Color definitions
│   ├── scratch_classifier.mlmodel      # Core ML scratch detection model
│   └── intensity_classifier.mlmodel    # Core ML intensity classifier
│
├── ScratchTracker Watch App/            # watchOS standalone app
│   └── ContentView.swift
│
├── ScratchTracker WatchKit Extension/   # watchOS extension
│   ├── WatchDetectionService.swift     # Watch-side detection
│   └── WatchDataStore.swift            # Watch data storage
│
├── backend/                             # Python FastAPI server
│   ├── main.py                         # FastAPI app entry point
│   ├── requirements.txt                # Python dependencies
│   ├── start_server.sh                 # Server startup script
│   ├── scratchtracker.db               # SQLite database (dev)
│   ├── app/
│   │   ├── __init__.py
│   │   ├── database.py                 # Database configuration
│   │   ├── models.py                   # SQLAlchemy models
│   │   ├── schemas.py                  # Pydantic schemas
│   │   ├── core/
│   │   │   ├── config.py               # App settings
│   │   │   └── security.py              # JWT authentication
│   │   ├── routers/                    # API endpoints
│   │   │   ├── auth.py                 # Authentication
│   │   │   ├── events.py               # Event CRUD
│   │   │   ├── stats.py                # Statistics
│   │   │   └── export.py               # Data export
│   │   └── services/
│   │       └── model_training.py       # ML model training
│   ├── models/                         # Trained ML models
│   │   ├── intensity_classifier.mlmodel
│   │   └── scratch_classifier.mlmodel
│   └── scripts/                        # Utility scripts
│       ├── init_db.py                  # Database initialization
│       ├── train_models.py             # Model training script
│       └── train_production_models.py  # Production training
│
└── light weight app.xcodeproj/         # Xcode project configuration
```

## 5. Prerequisites

### macOS Requirements

- **macOS**: 13.0 (Ventura) or later (for Xcode 15+)
- **RAM**: 8 GB minimum, 16 GB recommended
- **Storage**: 10 GB free space for Xcode and simulators

### Xcode

- **Xcode**: 15.0 or later
- **Command Line Tools**: Installed via Xcode Preferences → Locations
- **iOS Simulator**: Included with Xcode (iOS 17.0+ recommended)

### Python

- **Python**: 3.8 or later (3.9+ recommended)
- **pip**: Included with Python 3.4+
- **Virtual Environment**: `venv` (included with Python 3.3+)

### Simulator Requirements

- **iOS Simulator**: iPhone 14 Pro or later (for best performance)
- **watchOS Simulator**: Apple Watch Series 8 or later (optional, for watch app testing)

## 6. Environment Setup

### Python Virtual Environment

1. **Navigate to backend directory**:
   ```bash
   cd backend
   ```

2. **Create virtual environment**:
   ```bash
   python3 -m venv venv
   ```

3. **Activate virtual environment**:
   ```bash
   # macOS/Linux
   source venv/bin/activate
   
   # Windows (if using Git Bash or WSL)
   source venv/Scripts/activate
   ```

4. **Install dependencies**:
   ```bash
   pip install --upgrade pip
   pip install -r requirements.txt
   ```

### Environment Variables

Create a `.env` file in the `backend/` directory (optional, defaults are provided):

```env
# Database (optional - defaults to SQLite)
DATABASE_URL=postgresql://user:password@localhost:5432/scratchtracker
# Or use SQLite (default): sqlite:///./scratchtracker.db

# Security (change in production!)
SECRET_KEY=your-secret-key-change-in-production
ALGORITHM=HS256
ACCESS_TOKEN_EXPIRE_MINUTES=30

# API Configuration
API_V1_PREFIX=/api/v1
CORS_ORIGINS=["http://localhost:3000","http://localhost:8080"]

# Model Training (optional)
MODEL_TRAINING_DATA_PATH=./reference_datasets
MODEL_OUTPUT_PATH=./models
```

**Note**: The app works without a `.env` file using sensible defaults (SQLite database, development settings).

### Database Initialization

The database is automatically initialized on first server startup. To manually initialize:

```bash
cd backend
python scripts/init_db.py
```

## 7. Running the Project Locally

### Starting the Python Backend

1. **Activate virtual environment** (if not already active):
   ```bash
   cd backend
   source venv/bin/activate
   ```

2. **Start the server**:
   ```bash
   # Option 1: Use the startup script
   ./start_server.sh
   
   # Option 2: Run directly with uvicorn
   python -m uvicorn main:app --reload --host 0.0.0.0 --port 8000
   ```

3. **Verify server is running**:
   - Open browser: http://localhost:8000
   - API docs: http://localhost:8000/docs
   - Health check: http://localhost:8000/health

**Important**: The server binds to `0.0.0.0:8000` to accept both IPv4 (`127.0.0.1`) and IPv6 (`::1`) connections, which is required for iOS Simulator compatibility.

### Running the Swift App in Xcode

1. **Open the project**:
   ```bash
   open "light weight app.xcodeproj"
   ```

2. **Select target**:
   - Choose "light weight app" scheme for iPhone
   - Choose "ScratchTracker Watch App" for watchOS testing

3. **Select simulator or device**:
   - **Simulator**: iPhone 15 Pro (or any iOS 17+ device)
   - **Physical Device**: Connect iPhone via USB, select it in Xcode

4. **Build and Run**:
   - Press `Cmd + R` or click the Play button
   - Wait for build to complete and app to launch

### Default Ports and IPC

- **Backend API**: `http://127.0.0.1:8000` (simulator) or `http://[YOUR_MAC_IP]:8000` (physical device)
- **API Base Path**: `/api/v1`
- **Watch Connectivity**: Uses `WatchConnectivity` framework (no network required)

## 8. Simulator Setup & Testing

### Running on iOS Simulator

1. **Launch Simulator**:
   - In Xcode: `Xcode → Open Developer Tool → Simulator`
   - Or: `xcrun simctl list devices` (command line)

2. **Select Device**:
   - Recommended: **iPhone 15 Pro** (iOS 17.0+)
   - Alternative: iPhone 14 Pro, iPhone 13 Pro

3. **Run the App**:
   - Select simulator in Xcode scheme dropdown
   - Press `Cmd + R` to build and run

4. **Verify Backend Connection**:
   - The app automatically connects to `http://127.0.0.1:8000` in simulator
   - Check Xcode console for connection status
   - If connection fails, ensure backend is running on `0.0.0.0:8000`

### Recommended Simulator Device

- **iPhone 15 Pro** (iOS 17.2+): Best performance, latest features
- **iPhone 14 Pro** (iOS 16.0+): Good alternative

### Debugging Tips in Simulator

1. **View Console Logs**:
   - Xcode bottom panel → Console tab
   - Filter by "ScratchTracker" or "ScratchDetectionService"

2. **Network Debugging**:
   - Check backend logs for incoming requests
   - Use Network Link Conditioner (Xcode → Open Developer Tool) to simulate network conditions

3. **Motion Simulation**:
   - Simulator doesn't have real motion sensors
   - App uses simulated detection in DEBUG mode (see `ScratchDetectionService.swift`)
   - For real motion testing, use a physical device

4. **Watch App Testing**:
   - Requires watchOS Simulator (paired with iPhone Simulator)
   - Or test on physical Apple Watch paired with iPhone

## 9. Xbox Controller Testing

### Connecting Xbox Controller

#### USB Connection (Recommended for Testing)

1. **Connect via USB**:
   - Plug Xbox controller into Mac using USB-C to USB-A adapter (if needed)
   - macOS should recognize it automatically

2. **Verify Connection**:
   - Open **System Settings → Game Controllers**
   - Controller should appear in the list

#### Bluetooth Connection

1. **Put Controller in Pairing Mode**:
   - Xbox Wireless Controller: Hold **Xbox button** + **Pair button** (top) until it flashes
   - Xbox Elite Controller: Same process

2. **Pair on macOS**:
   - Open **System Settings → Bluetooth**
   - Select controller from available devices
   - Click "Connect"

3. **Verify Connection**:
   - Controller should show as "Connected" in Bluetooth settings
   - Test in System Settings → Game Controllers

### macOS Controller Support

- **Native Support**: macOS 11.0+ (Big Sur) has built-in Xbox controller support
- **No Drivers Required**: Works out of the box
- **Game Controller Framework**: Available for app development

### iOS Controller Support

- **iOS 14.0+**: Native Xbox controller support
- **MFi Controllers**: Also supported (Made for iPhone)
- **Simulator Limitation**: iOS Simulator does **not** support physical controllers
- **Physical Device Required**: Must test controller input on a real iPhone/iPad

### Verifying Controller Input in Simulator

**Important**: iOS Simulator cannot receive input from physical controllers. To test controller functionality:

1. **Use Physical Device**:
   - Connect iPhone/iPad via USB
   - Select device in Xcode scheme
   - Build and run on device
   - Connect Xbox controller via Bluetooth to the iOS device

2. **Simulate Controller Input** (Development):
   - Use Xcode's I/O → Game Controller → Simulate Game Controller
   - Or implement mock controller input in DEBUG builds

### Troubleshooting Controller Detection Issues

#### Controller Not Detected on macOS

1. **Check USB Connection**:
   - Try different USB port
   - Use original Xbox USB cable
   - Check System Settings → Game Controllers

2. **Reset Controller**:
   - Disconnect and reconnect
   - Restart macOS if needed

3. **Bluetooth Issues**:
   - Forget device in Bluetooth settings
   - Re-pair controller
   - Ensure controller firmware is up to date

#### Controller Not Working in iOS App

1. **Physical Device Required**:
   - Simulator doesn't support controllers
   - Must test on real iPhone/iPad

2. **iOS Version**:
   - Ensure iOS 14.0+ for Xbox controller support
   - Check device compatibility

3. **App Permissions**:
   - No special permissions needed for game controllers
   - Verify app targets iOS 14.0+

4. **Controller Pairing**:
   - Pair controller directly to iOS device (not Mac)
   - Settings → Bluetooth on iPhone
   - Ensure controller is in range

#### Controller Input Not Recognized

1. **Check Game Controller Framework**:
   - Verify app imports `GameController` framework
   - Check controller connection status in code

2. **Debug Logging**:
   - Add print statements for controller events
   - Check Xcode console for controller input

3. **Test in Other Apps**:
   - Verify controller works in other iOS games
   - If not, issue is with controller/device pairing

## 10. Build & Packaging

### Building the Swift App

1. **Debug Build** (Development):
   ```bash
   # In Xcode: Product → Build (Cmd + B)
   # Or command line:
   xcodebuild -project "light weight app.xcodeproj" \
              -scheme "light weight app" \
              -configuration Debug \
              -sdk iphonesimulator \
              -destination 'platform=iOS Simulator,name=iPhone 15 Pro'
   ```

2. **Release Build** (Distribution):
   ```bash
   xcodebuild -project "light weight app.xcodeproj" \
              -scheme "light weight app" \
              -configuration Release \
              -sdk iphoneos \
              -archivePath "./build/light-weight-app.xcarchive" \
              archive
   ```

3. **Export IPA** (for TestFlight/App Store):
   - Xcode: `Product → Archive`
   - Window → Organizer → Distribute App

### Python Packaging

The backend doesn't require packaging for development. For production deployment:

1. **Create requirements lock file** (optional):
   ```bash
   pip freeze > requirements-lock.txt
   ```

2. **Docker** (recommended for production):
   ```dockerfile
   FROM python:3.9-slim
   WORKDIR /app
   COPY requirements.txt .
   RUN pip install -r requirements.txt
   COPY . .
   CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]
   ```

## 11. Common Issues & Troubleshooting

### Python Environment Issues

**Problem**: `python3: command not found`

**Solution**:
```bash
# Install Python via Homebrew
brew install python3

# Or download from python.org
```

**Problem**: `ModuleNotFoundError` when running backend

**Solution**:
```bash
# Ensure virtual environment is activated
source backend/venv/bin/activate

# Reinstall dependencies
pip install -r backend/requirements.txt
```

**Problem**: Database connection errors

**Solution**:
- Check `DATABASE_URL` in `.env` file
- For SQLite: Ensure `backend/` directory is writable
- For PostgreSQL: Verify database exists and credentials are correct

### Simulator Not Launching

**Problem**: Simulator fails to start or app crashes on launch

**Solutions**:
1. **Reset Simulator**:
   ```bash
   xcrun simctl erase all
   ```

2. **Check Xcode Version**:
   - Ensure Xcode 15.0+ is installed
   - Update via App Store if needed

3. **Clean Build**:
   - Xcode: `Product → Clean Build Folder` (Shift + Cmd + K)
   - Delete `DerivedData` folder

4. **Check Deployment Target**:
   - Verify iOS deployment target matches simulator version
   - Project Settings → General → Deployment Info

### Controller Not Detected

**Problem**: Xbox controller not recognized

**Solutions**:
- **macOS**: Use System Settings → Game Controllers to verify
- **iOS**: Must use physical device (Simulator doesn't support controllers)
- **Bluetooth**: Re-pair controller, ensure it's connected to correct device
- **USB**: Try different cable/port, check System Settings

### Permission or Security Issues on macOS

**Problem**: "Python cannot be opened because it is from an unidentified developer"

**Solution**:
```bash
# Allow Python in System Settings → Privacy & Security
# Or remove quarantine attribute:
xattr -d com.apple.quarantine $(which python3)
```

**Problem**: Backend server connection refused from Simulator

**Solution**:
- Ensure backend binds to `0.0.0.0` (not `127.0.0.1`)
- Check firewall settings: System Settings → Network → Firewall
- Verify port 8000 is not in use: `lsof -i :8000`

**Problem**: "Network request failed" in iOS app

**Solution**:
- Verify backend is running: `curl http://localhost:8000/health`
- Check `NetworkConfig.swift` for correct base URL
- For physical device: Update `NetworkConfig.swift` with your Mac's IP address
- Check macOS firewall allows incoming connections

### Backend API Issues

**Problem**: CORS errors in browser/API client

**Solution**:
- Update `CORS_ORIGINS` in `backend/app/core/config.py`
- Add your frontend URL to allowed origins
- Restart backend server

**Problem**: Authentication fails

**Solution**:
- Check `SECRET_KEY` is set in `.env`
- Verify JWT token expiration settings
- Review `backend/app/core/security.py` for token validation

## 12. Contribution Guidelines

### Branch Naming

Use descriptive branch names with prefixes:

- `feature/`: New features
  - Example: `feature/watch-app-integration`
- `fix/`: Bug fixes
  - Example: `fix/simulator-connection-issue`
- `docs/`: Documentation updates
  - Example: `docs/update-readme`
- `refactor/`: Code refactoring
  - Example: `refactor/motion-detection-service`
- `test/`: Adding or updating tests
  - Example: `test/backend-api-endpoints`

### Commit Conventions

Follow conventional commits format:

```
<type>(<scope>): <subject>

<body>

<footer>
```

**Types**:
- `feat`: New feature
- `fix`: Bug fix
- `docs`: Documentation
- `style`: Code style (formatting, no logic change)
- `refactor`: Code refactoring
- `test`: Adding tests
- `chore`: Maintenance tasks

**Examples**:
```
feat(ios): Add weekly summary view

Implemented weekly statistics view with chart visualization
and comparison to previous weeks.

Closes #123
```

```
fix(backend): Resolve SQLite connection pool issue

Fixed database connection pool exhaustion by adding
proper connection cleanup in request handlers.
```

### Pull Request Process

1. Create feature branch from `main`
2. Make changes and commit following conventions
3. Push to remote and create pull request
4. Ensure all tests pass (if applicable)
5. Request review from maintainers
6. Address feedback and update PR
7. Merge after approval

---

## Additional Resources

- **API Documentation**: http://localhost:8000/docs (when backend is running)
- **FastAPI Docs**: https://fastapi.tiangolo.com/
- **SwiftUI Docs**: https://developer.apple.com/documentation/swiftui/
- **Core ML Docs**: https://developer.apple.com/documentation/coreml/

## License

[Add your license here]

## Support

For issues, questions, or contributions, please open an issue on the repository or contact the maintainers.
