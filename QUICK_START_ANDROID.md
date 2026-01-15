# Theatre Booking App - Quick Start Guide

## 🚀 Fastest Way to Run on Android

### Option 1: Automated Script (Recommended)

```bash
# Make script executable (first time only)
chmod +x launch_android.sh

# Run the script
./launch_android.sh
```

The script will automatically:
1. ✅ Check Flutter installation
2. ✅ Clean and get dependencies
3. ✅ Launch Android emulator
4. ✅ Wait for emulator to boot
5. ✅ Run the app

---

### Option 2: Manual Steps

```bash
# 1. Launch emulator
flutter emulators --launch Pixel_9_Pro

# 2. Wait 60 seconds for emulator to boot

# 3. Run the app
flutter run
```

---

## 📱 Available Emulators

You have 3 Android emulators configured:
- `Medium_Phone_API_36` - Medium Phone API 36
- `Pixel_8_Pro` - Pixel 8 Pro
- `Pixel_9_Pro` - Pixel 9 Pro (Recommended)

---

## ⚠️ Troubleshooting

### Emulator shows as "unsupported"

**Solution: Restart ADB and emulator**
```bash
# Kill and restart ADB
adb kill-server
adb start-server

# Relaunch emulator
flutter emulators --launch Pixel_9_Pro

# Wait 60 seconds, then run
flutter run
```

### "No devices found"

**Solution: Cold boot the emulator**
1. Open Android Studio
2. Tools → Device Manager
3. Click dropdown next to emulator → **Cold Boot Now**
4. Wait for boot to complete
5. Run `flutter run`

### Build fails

**Solution: Clean and rebuild**
```bash
flutter clean
flutter pub get
flutter run
```

---

## 📚 Complete Documentation

For detailed setup instructions, see:
- **[ANDROID_SETUP.md](./ANDROID_SETUP.md)** - Complete Android setup guide from scratch

---

## 🎯 What This App Does

**Theatre Booking App** - A Flutter app for seat reservations

Features:
- 🎭 Visual seat selection with color-coded status
- 👤 User registration and login (optional)
- 👻 Guest booking support
- 💾 Local data persistence
- 🎨 Material Design 3 UI

---

## 🔧 Useful Commands

```bash
# List all devices
flutter devices

# List emulators
flutter emulators

# Run on specific device
flutter run -d emulator-5554

# Build release APK
flutter build apk --release

# Hot reload (while running)
Press 'r' in terminal

# Quit app
Press 'q' in terminal
```

---

## 📖 Platform Support

This app runs on:
- ✅ **Android** (phones, tablets, emulators)
- ✅ **Web** (Chrome, Firefox, Safari)

To run on web:
```bash
flutter run -d chrome
```

---

## 🆘 Need Help?

1. Check [ANDROID_SETUP.md](./ANDROID_SETUP.md) for detailed troubleshooting
2. Run `flutter doctor -v` to check your setup
3. Ensure Android Studio and emulators are properly configured

---

**First build takes 3-5 minutes. Subsequent builds: 10-30 seconds.**

Happy coding! 🎉
