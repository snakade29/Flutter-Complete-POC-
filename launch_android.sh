#!/bin/bash

# Theatre Booking App - Android Launch Script
# This script automates the process of launching the Android emulator and running the app

echo "🎬 Theatre Booking App - Android Launcher"
echo "=========================================="
echo ""

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Step 1: Check if Flutter is installed
echo "📋 Step 1: Checking Flutter installation..."
if ! command -v flutter &> /dev/null; then
    echo -e "${RED}❌ Flutter is not installed or not in PATH${NC}"
    echo "Please install Flutter from: https://docs.flutter.dev/get-started/install"
    exit 1
fi
echo -e "${GREEN}✅ Flutter found: $(flutter --version | head -n 1)${NC}"
echo ""

# Step 2: Clean and get dependencies
echo "📋 Step 2: Cleaning project and getting dependencies..."
flutter clean > /dev/null 2>&1
flutter pub get
echo -e "${GREEN}✅ Dependencies resolved${NC}"
echo ""

# Step 3: List available emulators
echo "📋 Step 3: Checking available emulators..."
EMULATORS=$(flutter emulators 2>&1)
echo "$EMULATORS"
echo ""

# Extract emulator IDs (simple parsing)
EMULATOR_ID=$(echo "$EMULATORS" | grep -E "^[a-zA-Z0-9_]+" | grep -v "Id" | head -n 1 | awk '{print $1}')

if [ -z "$EMULATOR_ID" ]; then
    echo -e "${RED}❌ No emulators found${NC}"
    echo "Please create an emulator using Android Studio:"
    echo "  1. Open Android Studio"
    echo "  2. More Actions → Virtual Device Manager"
    echo "  3. Create Device"
    exit 1
fi

echo -e "${YELLOW}📱 Using emulator: $EMULATOR_ID${NC}"
echo ""

# Step 4: Launch emulator
echo "📋 Step 4: Launching Android emulator..."
echo "This may take 30-60 seconds..."
flutter emulators --launch "$EMULATOR_ID" > /dev/null 2>&1 &

# Wait for emulator to boot
echo "⏳ Waiting for emulator to boot..."
WAIT_TIME=0
MAX_WAIT=90

while [ $WAIT_TIME -lt $MAX_WAIT ]; do
    DEVICES=$(adb devices 2>&1 | grep "device$" | grep -v "List of devices")
    if [ ! -z "$DEVICES" ]; then
        echo -e "${GREEN}✅ Emulator is ready!${NC}"
        break
    fi
    sleep 2
    WAIT_TIME=$((WAIT_TIME + 2))
    echo -n "."
done
echo ""

if [ $WAIT_TIME -ge $MAX_WAIT ]; then
    echo -e "${RED}❌ Emulator failed to start within ${MAX_WAIT} seconds${NC}"
    echo "Please try launching manually:"
    echo "  flutter emulators --launch $EMULATOR_ID"
    exit 1
fi

# Step 5: Verify device is detected
echo "📋 Step 5: Verifying device connection..."
sleep 5  # Extra wait to ensure device is fully ready
flutter devices
echo ""

# Step 6: Run the app
echo "📋 Step 6: Building and running the app..."
echo -e "${YELLOW}⚠️  First build may take 3-5 minutes${NC}"
echo ""

flutter run

# Note: The script will stay running while the app is running
# Press 'q' in the terminal to quit the app
