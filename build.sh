#!/bin/bash

# VR App Build Script for macOS
# This script automates the entire build process

set -e # Exit on error

echo "🚀 VR App Build Script"
echo "====================="

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check if running on macOS
if [[ "$OSTYPE" != "darwin"* ]]; then
    echo -e "${RED}Error: This script requires macOS${NC}"
    exit 1
fi

# Check if Xcode is installed
if ! command -v xcodebuild &> /dev/null; then
    echo -e "${RED}Error: Xcode not found. Please install from App Store.${NC}"
    exit 1
fi

echo -e "${GREEN}✓ Xcode found$(NC)"

# Set variables
SCHEME="VRApp"
BUILD_DIR="./build"
ARCHIVE_PATH="$BUILD_DIR/VRApp.xcarchive"
IPA_OUTPUT="$BUILD_DIR/ipa"
DATE=$(date +%Y%m%d_%H%M%S)

# Clean build directory
echo -e "${YELLOW}Cleaning build directory...${NC}"
rm -rf "$BUILD_DIR"
mkdir -p "$IPA_OUTPUT"

# Build archive
echo -e "${YELLOW}Building archive...${NC}"
xcodebuild -scheme "$SCHEME" \
    -configuration Release \
    -derivedDataPath "$BUILD_DIR" \
    -archivePath "$ARCHIVE_PATH" \
    archive

if [ ! -d "$ARCHIVE_PATH" ]; then
    echo -e "${RED}Archive creation failed${NC}"
    exit 1
fi

echo -e "${GREEN}✓ Archive created${NC}"

# Export IPA
echo -e "${YELLOW}Exporting IPA...${NC}"
xcodebuild -exportArchive \
    -archivePath "$ARCHIVE_PATH" \
    -exportOptionsPlist ExportOptions.plist \
    -exportPath "$IPA_OUTPUT" \
    -allowProvisioningUpdates

# Check if IPA was created
IPA_FILE=$(find "$IPA_OUTPUT" -name "*.ipa" -type f | head -1)

if [ -z "$IPA_FILE" ]; then
    echo -e "${RED}IPA export failed${NC}"
    exit 1
fi

# Success
echo -e "${GREEN}✓ Build complete!${NC}"
echo -e "${GREEN}IPA: $IPA_FILE${NC}"
echo ""
echo "Next steps:"
echo "1. Copy the IPA file to your Windows/Mac"
echo "2. Use Altstore to sideload to your iPhone"
echo "3. Or connect iPhone and drag into Xcode"
echo ""
echo "To install with Altstore:"
echo "  - Download from https://altstore.io/"
echo "  - Open Altstore"
echo "  - Connect iPhone via USB"
echo "  - Click '+' and select the IPA"
