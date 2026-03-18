# Building and Deploying VR App - Detailed Guide for Windows Users

## The Challenge
You're on Windows, but iOS apps must be built on Mac (Apple's requirement). Here are your realistic options:

---

## Option 1: Use Altstore (Recommended for Windows Users) ⭐

**Altstore** lets you sideload apps to iPhone without needing Xcode!

### Steps:

1. **Get a Mac to build the IPA** (required once)
   - Borrow a Mac, use a friend's, or rent cloud Mac
   - Transfer all the Swift code files to Mac
   - On Mac: Run `bash build.sh` (use this from this folder)
   - Download the generated IPA file to your Windows PC

2. **Install Altstore on Windows**
   - Go to: https://altstore.io/
   - Download Altstore for Windows
   - Install it

3. **Set up Altstore**
   - Open Altstore
   - Sign in with your Apple ID
   - Create an app-specific password:
     - Go to https://appleid.apple.com/
     - Click "Security"
     - Generate "App-specific password"
     - Use this in Altstore (not your regular password!)

4. **Connect iPhone & Install App**
   - Connect iPhone via USB cable to Windows PC
   - Open Altstore
   - Click the "+" button
   - Select the IPA file you downloaded
   - App installs automatically!

5. **Trust the Certificate**
   - On iPhone: Settings → General → VPN & Device Management
   - Find the certificate for your Apple ID
   - Tap "Trust"
   - App is now usable!

---

## Option 2: Cloud Mac Services

### MacInCloud
- Visit: https://www.macincloud.com/
- Rent a Mac by the hour (~$20/month for basic)
- Remote in and build the app
- Download IPA to Windows PC
- Use Altstore to install

### Other Services
- Mac Stadium
- Rent-a-Mac
- MacStadium

---

## Option 3: GitHub Actions (Fully Automated) ⚡

If you know Git/GitHub:

1. **Push code to GitHub**
   ```
   git push
   ```

2. **GitHub automatically builds** (free!)
   - See the Actions tab
   - Wait for build to finish
   - Download IPA from artifacts

3. **Use Altstore to install**

See `.github/workflows/build-ios.yml` for GitHub Actions config.

---

## Once You Have the IPA File

### Method A: Altstore (Easiest)
```
Altstore → "+" → Select IPA → Connect iPhone → Done
```

### Method B: iCloud Drive (Works Anywhere)
1. Put IPA in iCloud Drive
2. On iPhone: Files app → iCloud Drive
3. Download the IPA
4. Click it → "Share" → "Save to Files"
5. App installs

### Method C: iTunes/Finder (Old Method)
- Connect iPhone
- Open iTunes/Finder
- Drag IPA file
- Should install

---

## Understanding the Process

```
Your Windows PC
     ↓
  [Transfer Swift Code to Mac]
     ↓
   Mac (with Xcode)
     ↓
  [Run: bash build.sh]
     ↓
  IPA file generated
     ↓
  [Download to Windows]
     ↓
  Windows PC with Altstore
     ↓
  [Install to iPhone via USB]
     ↓
  ✅ App ready on iPhone!
```

---

## Using the PC Server (After App is Installed)

### On Your Windows PC:

```bash
# Install Python packages
pip install mss opencv-python pillow pyautogui

# Find your PC's IP address
ipconfig
# Look for IPv4 Address (e.g., 192.168.1.100)

# Run the VR server
python vr_pc_server.py 5000

# Keep this running while you use the app
```

### On Your iPhone:

1. Launch VR App
2. Enter PC IP (from ipconfig)
3. Enter Port: 5000
4. Tap "Connect to VR"
5. Phone shows split-screen VR view
6. Move phone = move camera on PC
7. Done!

---

## Troubleshooting

### "Altstore can't find my iPhone"
- Restart iPhone
- Unplug and replug USB cable
- Reinstall USB drivers on Windows
- Try different USB port

### "Certificate not trusted"
- Settings → General → VPN & Device Management
- Find your Apple ID certificate
- Click "Trust"

### "App installation failed"
- Make sure you signed in with correct Apple ID in Altstore
- Restart Altstore
- Try a different USB cable

### "No connection from phone to PC"
- Check IP address is correct (ipconfig)
- Both on same WiFi network
- Disable Windows Firewall or add exception
- Restart PC server

### "Video is black"
- PC server might be running on wrong port
- Check console for errors
- Try port 5555 instead of 5000

---

## Cost Breakdown

- **Altstore**: FREE ✓
- **Swift Code**: FREE ✓  
- **PC Server**: FREE ✓
- **Mac to Build**: 
  - Borrow: FREE
  - Cloud: ~$20/month
  - Your own: ~$1000+

**Total: FREE to $20/month** (just for first build)

---

## Quick Command Reference

### On Mac (to build)
```bash
cd /path/to/vr-app
bash build.sh
# IPA at: build/ipa/VRApp.ipa
```

### On Windows (to run server)
```bash
pip install mss opencv-python pillow pyautogui
python vr_pc_server.py 5000
ipconfig  # Get IP address
```

### On iPhone
- Launch app
- Enter PC IP + port 5000
- Connect
- Enjoy VR!

---

## Next Steps

1. **Transfer the Swift files to a Mac** (find one to borrow or rent)
2. **Run `bash build.sh`** on Mac
3. **Download IPA to Windows**
4. **Install Altstore on Windows**
5. **Use Altstore to install IPA to iPhone**
6. **Run Python server on Windows PC**
7. **Connect from iPhone app**
8. **Play VR games!**

Need help? All Swift code is ready to go - just need Mac to compile once!
