# Android Setup Guide - Theatre Booking App

Complete guide to run the Flutter Theatre Booking app on Android from scratch.

---

## Prerequisites

### 1. Install Required Software

#### Flutter SDK
```bash
# Verify Flutter is installed
flutter --version

# If not installed, download from: https://docs.flutter.dev/get-started/install
```

#### Android Studio
1. Download from: https://developer.android.com/studio
2. Install Android Studio
3. During installation, ensure these components are selected:
   - Android SDK
   - Android SDK Platform
   - Android Virtual Device (AVD)

#### Android SDK Command Line Tools
Open Android Studio → Settings/Preferences → Appearance & Behavior → System Settings → Android SDK
- **SDK Platforms tab**: Install at least one Android version (recommended: Android 13 or higher)
- **SDK Tools tab**: Ensure these are installed:
  - Android SDK Build-Tools
  - Android SDK Platform-Tools
  - Android Emulator
  - Intel x86 Emulator Accelerator (if using Intel Mac)

---

## Step-by-Step Setup

### Step 1: Verify Flutter Doctor

```bash
flutter doctor
```

**Expected output should show:**
- ✅ Flutter (Channel stable)
- ✅ Android toolchain - develop for Android devices
- ✅ Android Studio

**If Android toolchain shows issues:**
```bash
# Accept Android licenses
flutter doctor --android-licenses
```

### Step 2: Create an Android Virtual Device (AVD)

#### Option A: Using Android Studio (Recommended)

1. Open Android Studio
2. Click **More Actions** → **Virtual Device Manager**
3. Click **Create Device**
4. Select a device definition (e.g., **Pixel 9 Pro** or **Pixel 8**)
5. Click **Next**
6. Select a system image:
   - Recommended: **API 35 (Android 15)** or **API 34 (Android 14)**
   - Click **Download** if not already downloaded
7. Click **Next**, then **Finish**

#### Option B: Using Command Line

```bash
# List available emulators
flutter emulators

# If no emulators exist, create one
flutter emulators --create --name my_android_emulator
```

### Step 3: Navigate to Project Directory

```bash
cd "/Users/testvagrant/Downloads/Booking App-Flutter"
```

### Step 4: Clean and Get Dependencies

```bash
# Clean previous builds
flutter clean

# Get dependencies
flutter pub get
```

### Step 5: Start Android Emulator

#### Option A: Using Flutter Command

```bash
# List available emulators
flutter emulators

# Launch an emulator (replace with your emulator name)
flutter emulators --launch Pixel_9_Pro
```

#### Option B: Using Android Studio

1. Open Android Studio
2. Click **More Actions** → **Virtual Device Manager**
3. Click the **Play** button (▶️) next to your emulator

#### Option C: Using Command Line Directly

```bash
# List available AVDs
emulator -list-avds

# Launch emulator (replace 'Pixel_9_Pro' with your AVD name)
emulator -avd Pixel_9_Pro &
```

**Wait 30-60 seconds** for the emulator to fully boot up.

### Step 6: Verify Emulator is Running

```bash
flutter devices
```

**Expected output:**
```
Found 3 connected devices:
  sdk gphone64 arm64 (mobile) • emulator-5554 • android-arm64 • Android 15 (API 35)
  macOS (desktop)             • macos         • darwin-arm64  • macOS 15.6.1
  Chrome (web)                • chrome        • web-javascript • Google Chrome
```

### Step 7: Run the App

```bash
# Run on the first available Android device
flutter run

# OR specify the emulator explicitly
flutter run -d emulator-5554
```

**First build will take 3-5 minutes** as Gradle downloads dependencies.

---

## Troubleshooting

### Issue 1: "No devices found" or "unsupported"

**Symptoms:**
```
No supported devices found with name or id matching 'emulator-5554'
sdk gphone64 arm64 (mobile) • emulator-5554 • unsupported • Android null (API null)
```

**Solutions:**

1. **Restart the emulator:**
   ```bash
   # Kill existing emulator
   adb kill-server
   adb start-server
   
   # Relaunch emulator
   flutter emulators --launch Pixel_9_Pro
   
   # Wait 60 seconds, then check
   flutter devices
   ```

2. **Check ADB connection:**
   ```bash
   # List connected devices
   adb devices
   
   # Should show:
   # emulator-5554   device
   ```

3. **Cold boot the emulator:**
   - Open Android Studio → Virtual Device Manager
   - Click dropdown next to emulator → **Cold Boot Now**

4. **Create a new emulator:**
   ```bash
   flutter emulators --create --name fresh_emulator
   flutter emulators --launch fresh_emulator
   ```

### Issue 2: Emulator won't start

**Solutions:**

1. **Check virtualization is enabled:**
   - On Mac: Virtualization is usually enabled by default
   - Verify in System Settings → General → About → System Report → Hardware

2. **Free up disk space:**
   - Emulators need at least 8GB free space
   ```bash
   df -h
   ```

3. **Increase emulator RAM:**
   - Android Studio → Virtual Device Manager
   - Edit emulator → Show Advanced Settings
   - Increase RAM to 2048 MB or higher

### Issue 3: Gradle build fails

**Solutions:**

1. **Clear Gradle cache:**
   ```bash
   cd android
   ./gradlew clean
   cd ..
   flutter clean
   flutter pub get
   ```

2. **Update Gradle wrapper:**
   ```bash
   cd android
   ./gradlew wrapper --gradle-version=8.0
   cd ..
   ```

### Issue 4: "Android SDK not found"

**Solution:**
```bash
# Set Android SDK path (adjust path as needed)
export ANDROID_HOME=$HOME/Library/Android/sdk
export PATH=$PATH:$ANDROID_HOME/emulator
export PATH=$PATH:$ANDROID_HOME/platform-tools

# Add to ~/.zshrc to make permanent
echo 'export ANDROID_HOME=$HOME/Library/Android/sdk' >> ~/.zshrc
echo 'export PATH=$PATH:$ANDROID_HOME/emulator' >> ~/.zshrc
echo 'export PATH=$PATH:$ANDROID_HOME/platform-tools' >> ~/.zshrc
```

---

## Alternative: Run on Physical Android Device

### Setup

1. **Enable Developer Options on your Android phone:**
   - Go to Settings → About Phone
   - Tap "Build Number" 7 times
   - Developer Options will appear in Settings

2. **Enable USB Debugging:**
   - Settings → Developer Options
   - Enable "USB Debugging"

3. **Connect phone via USB cable**

4. **Authorize computer:**
   - A popup will appear on your phone
   - Tap "Allow" to authorize USB debugging

### Run App

```bash
# Check device is connected
flutter devices

# Run on physical device
flutter run
```

---

## Quick Reference Commands

```bash
# Check Flutter setup
flutter doctor -v

# List emulators
flutter emulators

# Launch emulator
flutter emulators --launch <emulator_name>

# List connected devices
flutter devices

# Run app (auto-selects device if only one)
flutter run

# Run on specific device
flutter run -d <device_id>

# Build APK for distribution
flutter build apk --release

# Build App Bundle (for Play Store)
flutter build appbundle --release

# Hot reload (while app is running)
# Press 'r' in terminal

# Hot restart (while app is running)
# Press 'R' in terminal

# Quit app
# Press 'q' in terminal
```

---

## Build Release APK

Once development is complete, build a release APK:

```bash
# Build release APK
flutter build apk --release

# APK location:
# build/app/outputs/flutter-apk/app-release.apk
```

Install on device:
```bash
adb install build/app/outputs/flutter-apk/app-release.apk
```

---

## Performance Tips

1. **Use release mode for testing performance:**
   ```bash
   flutter run --release
   ```

2. **Enable hardware acceleration:**
   - Ensure your emulator uses hardware acceleration
   - Check in AVD settings: Graphics = Hardware - GLES 2.0

3. **Close unnecessary apps:**
   - Emulators are resource-intensive
   - Close other applications for better performance

---

## App Features on Android

All features work identically to the web version:

- ✅ User registration and login
- ✅ Guest booking
- ✅ Interactive seat selection
- ✅ Visual seat status (color-coded)
- ✅ Local data persistence (SharedPreferences)
- ✅ Material Design 3 UI

---

## Need Help?

1. **Check Flutter documentation:**
   - https://docs.flutter.dev/get-started/install
   - https://docs.flutter.dev/deployment/android

2. **Run Flutter doctor:**
   ```bash
   flutter doctor -v
   ```

3. **Check Android Studio setup:**
   - Ensure all SDK components are installed
   - Update to latest versions

4. **Common issues:**
   - Restart Android Studio
   - Restart emulator
   - Run `flutter clean && flutter pub get`
   - Restart computer (if all else fails)

---

## Summary

**Minimum steps to run:**
1. Install Flutter + Android Studio
2. Run `flutter doctor --android-licenses`
3. Create an emulator in Android Studio
4. `cd` to project directory
5. `flutter emulators --launch <emulator_name>`
6. Wait 60 seconds
7. `flutter run`

**First build:** 3-5 minutes  
**Subsequent builds:** 10-30 seconds

Enjoy your Theatre Booking app on Android! 🎉
