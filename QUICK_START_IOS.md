# Theatre Booking App - iOS Quick Start Guide

## 🚀 Fastest Way to Run on iOS (Mac Only)

### Option 1: Simulator (Recommended)

```bash
# 1. Open the iOS Simulator
open -a Simulator

# 2. Wait for the simulator to boot
# Verify it appears in the list:
flutter devices

# 3. Run the app
flutter run -d ios
```

---

## 🤖 Running Automation (Autopilot)

To run the automated tests, you need to start the app in **Test Mode** and then run the **Autopilot Script**.

### Step 1: Launch App in Test Mode
This wraps the app with the Autopilot server on port `8080`.

**For Simulator:**
```bash
flutter run -d ios -t lib/main_test.dart
```

**For Physical Device:**
1. Run on device:
   ```bash
   flutter run -d <device_id> -t lib/main_test.dart
   ```
2. Enable Port Forwarding (Required):
   ```bash
   # Requires libimobiledevice
   iproxy 8080 8080
   ```

### Step 2: Run the Test Script
Open a **new terminal** window:

```bash
cd test_driver
npm install  # Verify dependencies are installed
node autopilot_test.js
```

---

## ⚠️ Troubleshooting

### "No devices found"
**Solution: Open Simulator manually**
Flutter sometimes doesn't auto-launch the simulator.
1. Press `Cmd + Space`.
2. Type "Simulator" and press Enter.
3. Wait for it to boot.
4. Run `flutter devices` to verify.

### "CocoaPods not installed" or "pod install failed"
**Solution: Reinstall Pods**
```bash
cd ios
rm -rf Pods
rm Podfile.lock
pod install
cd ..
flutter run
```

### "Signing for Runner requires a development team"
**Solution: Run in Simulator**
Running on a physical device requires a valid Apple Developer Account.
-   Run on **Simulator** (no signing required for debug builds).
-   Or open `ios/Runner.xcworkspace` in Xcode -> Signing & Capabilities -> Add your Team.

---

## 🔧 Useful Commands

```bash
# List all devices
flutter devices

# Open iOS Simulator
open -a Simulator

# Build iOS App (Debug)
flutter build ios --simulator --debug

# Clean Project
flutter clean
flutter pub get
```

---

## 📖 Platform Support

This app runs on:
- ✅ **iOS** (Simulators, iPhones, iPads)
- ✅ **Android**
- ✅ **Web**
- ✅ **Desktop** (macOS)

Happy Coding! 🍎
