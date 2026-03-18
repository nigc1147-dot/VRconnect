# How to Build and Deploy the VR App as IPA

## Prerequisites
- Mac with Xcode installed (from App Store)
- Apple Developer Account (free tier works)
- Your Xcode project files

## Step 1: Open Project in Xcode
```bash
open VRApp.xcodeproj
```

## Step 2: Configure Project Settings
1. Select "VRApp" project in left sidebar
2. Select "VRApp" target
3. Go to "General" tab:
   - Update "Bundle Identifier" to something unique (e.g., `com.yourname.vr-phone`)
   - Select your team under "Team"
   - Set "iPhone" for supported devices

## Step 3: Fix Code Signing
1. Go to "Signing & Capabilities"
2. Check "Automatically manage signing"
3. Select your Apple ID team

## Step 4: Build the App
```bash
# Build for device
xcodebuild -scheme VRApp -configuration Release -derivedDataPath build

# Or use Xcode GUI:
# Select your iPhone in the top dropdown
# Product > Build
```

## Step 5: Export as IPA
Using Xcode GUI:
1. Select your connected iPhone device
2. Product > Archive
3. Wait for archive to complete
4. In Organizer window, click "Distribute App"
5. Select "Ad Hoc" (for testing) or "Enterprise"
6. Choose "Export" 
7. Save the IPA file

Using command line:
```bash
xcodebuild -exportArchive \
  -archivePath build/VRApp.xcarchive \
  -exportOptionsPlist ExportOptions.plist \
  -exportPath output/
```

## Step 6: Sideload to iPhone
### Option A: Use Xcode
1. Connect iPhone via USB
2. Product > Run (will install on connected device)

### Option B: Use Finder/Apple Configurator 2
1. Connect iPhone via USB
2. Open Finder
3. Drag and drop the IPA file into "General" tab

### Option C: Use Altstore (Easiest for testing)
1. Download Altstore from altstore.io
2. Install Altstore on your computer
3. Connect iPhone
4. Open Altstore
5. Click "+" and select the IPA file
6. App will be installed on your iPhone

## Step 7: Trust Developer Certificate
1. On iPhone: Settings > General > VPN & Device Management
2. Select your developer certificate
3. Tap "Trust"

## Troubleshooting

### "Could not find any iPhone"
- Ensure iPhone is connected and "Trust" is selected on device
- Try unplugging and replugging USB cable

### "Code signing" errors
- Make sure you've selected a team
- Check Apple Developer account is valid

### App doesn't compile
- Ensure Xcode version is 13+
- Check Info.plist is correct

## Testing Locally (Without Sideloading)

Run on Xcode simulator:
```bash
xcodebuild -scheme VRApp -configuration Debug -sdk iphonesimulator
```

Note: Simulator won't have gyroscope, so motion tracking won't work, but you can test the UI and connection logic.

## Minimal ExportOptions.plist
```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>method</key>
    <string>ad-hoc</string>
    <key>signingStyle</key>
    <string>automatic</string>
    <key>stripSwiftSymbols</key>
    <true/>
    <key>teamID</key>
    <string>YOUR_TEAM_ID</string>
    <key>destination</key>
    <string>export</string>
    <key>distributionBundleIdentifier</key>
    <string>com.yourname.vr-phone</string>
</dict>
</plist>
```

## What You'll Need to Update

1. **Bundle Identifier**: Change `com.example.vr-phone-connector` to your own
2. **Team ID**: Your Apple Developer Team ID
3. **Developer Certificate**: Select your certificate when building

That's it! The IPA file will be ready to sideload.
