# Setup and Launch Guide

## Prerequisites Check

If Flutter is not found in your PATH, you have a few options:

### Option 1: Install Flutter (if not installed)

1. Download Flutter SDK from: https://docs.flutter.dev/get-started/install/windows
2. Extract Flutter to a location like `C:\flutter` or `C:\src\flutter`
3. Add Flutter to your PATH:
   - Open System Properties → Environment Variables
   - Add `C:\flutter\bin` (or your Flutter path) to the PATH variable
   - Restart your terminal/PowerShell

### Option 2: Use Flutter with Full Path (if already installed)

If Flutter is installed but not in PATH, you can use the full path:

```powershell
# Example (adjust path to your Flutter installation):
C:\flutter\bin\flutter.bat pub get
C:\flutter\bin\flutter.bat run -d chrome
```

### Option 3: Use Flutter from Android Studio (if installed)

If you have Android Studio with Flutter plugin:
```powershell
# Flutter might be at:
$env:LOCALAPPDATA\Android\flutter\bin\flutter.bat
```

## Launching the App

Once Flutter is accessible:

1. **Navigate to project directory:**
   ```powershell
   cd "D:\Booking App-Flutter"
   ```

2. **Install dependencies:**
   ```powershell
   flutter pub get
   ```

3. **Launch on Chrome:**
   ```powershell
   flutter run -d chrome
   ```

   Or for web server mode:
   ```powershell
   flutter run -d web-server
   ```

## Troubleshooting

- **Flutter not found**: Make sure Flutter is installed and added to PATH
- **Chrome not found**: Install Google Chrome browser
- **Web support not enabled**: Run `flutter config --enable-web`
- **Dependencies error**: Run `flutter clean` then `flutter pub get`

## Quick Test

To verify Flutter is working:
```powershell
flutter --version
flutter doctor
```

