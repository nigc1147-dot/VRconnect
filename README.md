# VR Phone to PC Connection App

This is a VR companion app that allows you to connect your iPhone to your PC and use it as a VR headset to play games.

## Components

### iOS App (Swift)
- **ContentView.swift** - Main UI for connecting to PC
- **VRConnectionManager.swift** - Handles WiFi connection and motion tracking
- **VRVideoView.swift** - Displays video stream in stereoscopic VR mode
- **VRApp.swift** - App entry point

### PC Server (Python)
- **vr_pc_server.py** - Python server that runs on your PC

## Setup Instructions

### iOS App Setup
1. Open Xcode and create a new iOS App project
2. Copy all `.swift` files into your Xcode project
3. In Info.plist, add:
   - NSLocalNetworkUsageDescription
   - NSBonjourServiceTypes: `_vr._tcp`
   - NSMulticastDomainName for local discovery
4. Build and run on your iPhone

### PC Server Setup
1. Install Python 3.8+
2. Install required packages:
   ```bash
   pip install mss opencv-python pillow pyautogui
   ```
3. Run the server:
   ```bash
   python vr_pc_server.py 5000
   ```
   (Replace 5000 with your desired port)

## How to Use

1. **On PC**: Run `python vr_pc_server.py --port 5000`
2. **On iPhone**: 
   - Launch the VR app
   - Enter your PC's local IP address (find it with `ipconfig` on Windows)
   - Enter the port (default: 5000)
   - Tap "Connect"
3. **In VR Mode**: 
   - Phone will display split-screen stereoscopic video
   - Phone's motion (gyroscope) is sent to PC in real-time
   - Move your phone to control the game view

## Features

- WiFi-based connection (no cables needed)
- Real-time video streaming
- Gyroscope motion tracking (pitch, yaw, roll)
- Stereoscopic split-screen display
- Auto-landscape orientation in VR mode
- Connection status monitoring

## Motion Control Mapping

Phone motion is automatically sent to the PC and can be:
- Used as mouse movement for FPS games
- Integrated with VR frameworks (like OpenXR)
- Mapped to game-specific controls

## Troubleshooting

- **Can't connect**: Make sure both devices are on the same WiFi network
- **No video**: Check firewall settings, ensure port is open
- **Choppy video**: Reduce resolution or video quality in server
- **Motion lag**: Ensure stable WiFi connection

## Future Enhancements

- Touch input for game controls
- Better video compression
- Support for 180° or 90° video modes
- Controller simulation (button mapping)
- Network bandwidth optimization

## Notes

- The stereoscopic display uses side-by-side format
- Motion data is sent at ~60 FPS
- Video streams at adjustable framerates (default ~30 FPS)
- For best VR experience, use in dark environment with VR viewer/headset
