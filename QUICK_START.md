# Complete VR Phone to PC App - Build Guide

## ⚠️ Important: You Need a Mac to Build the IPA

Since you're on Windows, here are your options:

### Option 1: Use a Mac (Easiest)
- Borrow/use a Mac temporarily
- Run the build commands below

### Option 2: Cloud Services
- Use MacInCloud (macincloud.com)
- Remotely build on a Mac in the cloud
- Access via remote desktop

### Option 3: GitHub Actions (Free, Automated)
- Push code to GitHub
- Let CI automatically build the IPA
- Download from Actions artifacts

## Files Included

```
tokengraber/
├── ContentView.swift          # Main UI screen
├── VRConnectionManager.swift  # Connection & motion tracking
├── VRVideoView.swift          # Video display in VR mode
├── VRApp.swift                # App entry point
├── vr_pc_server.py            # PC server (run this on your computer)
├── VRApp/
│   ├── Info.plist             # App configuration
│   └── App.swift              # App delegate
├── VRApp.xcodeproj/
│   ├── project.pbxproj        # Xcode project
│   └── Config.xcconfig        # Build settings
├── BUILD_AND_DEPLOY.md        # Build instructions
└── README.md                  # Overview
```

## Quick Start (On a Mac)

### 1. Clone or Copy All Files to Mac

Transfer all files to your Mac:
- Option A: Use AirDrop
- Option B: Use Google Drive/Dropbox
- Option C: Upload to GitHub and clone

### 2. Open Project in Xcode

```bash
cd /path/to/tokengraber
open VRApp.xcodeproj
```

### 3. Update Bundle ID

1. Click "VRApp" in left sidebar
2. Click "VRApp" target
3. Select "General" tab
4. Change Bundle Identifier to something unique:
   - `com.yourname.vr-phone-connector`

### 4. Select Team

1. In same "General" tab
2. Under "Team" dropdown, select your Apple ID

### 5. Build & Export

**Option A: For Testing (Easiest)**
```bash
# Connect iPhone via USB
# In Xcode: Product > Run
# App will install on your phone
```

**Option B: Export as IPA**
```bash
# In Xcode:
# 1. Product > Archive
# 2. Window > Organizer
# 3. Click "Distribute App"
# 4. Select "Ad Hoc"
# 5. Save the IPA file
```

**Option C: Command Line Build**
```bash
xcodebuild -scheme VRApp \
  -configuration Release \
  -derivedDataPath build \
  -destination generic/platform=iOS

# Then export
xcodebuild -exportArchive \
  -archivePath build/VRApp.xcarchive \
  -exportOptionsPlist ExportOptions.plist \
  -exportPath ./ipa-output/
```

### 6. Sideload the IPA

#### Method A: Altstore (Easiest)
1. Download Altstore: https://altstore.io/
2. Install on your Mac/PC
3. Connect iPhone via USB
4. Open Altstore
5. Click "+" and select the IPA
6. App installs automatically

#### Method B: Using Xcode
1. Connect iPhone via USB
2. Drag IPA into Xcode
3. Or: Devices & Simulators > Drag IPA

#### Method C: Apple Configurator 2
1. Download from App Store
2. Connect iPhone
3. Drag IPA file

## How to Use the App

### On Your PC:

1. **Install Python dependencies:**
   ```bash
   pip install mss opencv-python pillow pyautogui
   ```

2. **Run the server:**
   ```bash
   python vr_pc_server.py 5000
   ```

3. **Get your PC's local IP:**
   ```bash
   # Windows PowerShell:
   ipconfig
   # Look for "IPv4 Address" like 192.168.1.100
   
   # Mac/Linux:
   ifconfig
   ```

### On Your iPhone:

1. Launch the VR app
2. Enter your PC's IP address (e.g., `192.168.1.100`)
3. Enter the port: `5000`
4. Tap "Connect to VR"
5. Phone display splits into VR stereoscopic view
6. Move your phone - gyroscope data sends to PC in real-time
7. PC screen streams to your phone

## What Should Happen

- ✅ Video from PC appears on phone in split-screen VR format
- ✅ Moving phone moves the camera view on PC
- ✅ Latency should be <100ms on good WiFi
- ✅ FPS indicator shows on app

## Troubleshooting

| Problem | Solution |
|---------|----------|
| App won't connect | Check PC is on same WiFi, verify IP address, check firewall |
| Black screen | Ensure PC server is running, check console for errors |
| Choppy video | WiFi might be congested, reduce quality in server |
| Motion lag | Reduce video resolution for better motion responsiveness |
| App crashes | Check Console in Xcode for error logs |

## GitHub Actions (Automated Builds)

If you  have GitHub, create `.github/workflows/build-ios.yml`:

```yaml
name: Build iOS App

on: [push]

jobs:
  build:
    runs-on: macos-latest
    steps:
      - uses: actions/checkout@v2
      - name: Build
        run: xcodebuild -scheme VRApp -configuration Release
      - name: Upload
        uses: actions/upload-artifact@v2
        with:
          name: VRApp-build
          path: build/
```

Push to GitHub and builds run automatically!

## Next Steps

1. **Transfer files to Mac** (or use cloud build)
2. **Run build** from Xcode or command line
3. **Export IPA**
4. **Sideload to iPhone**
5. **Run PC server**
6. **Connect and test!**

Questions? Check BUILD_AND_DEPLOY.md or README.md.
