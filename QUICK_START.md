# Quick Start Guide - Launch Theatre Booking App

## Current Status
❌ **Flutter is not installed on your system**

## Installation Steps

### Step 1: Install Flutter

1. **Download Flutter SDK:**
   - Visit: https://docs.flutter.dev/get-started/install/windows
   - Download the latest stable Flutter SDK (ZIP file)

2. **Extract Flutter:**
   - Extract the ZIP to a location like:
     - `C:\flutter` (recommended)
     - `C:\src\flutter`
     - Or any folder you prefer

3. **Add Flutter to PATH:**
   - Press `Win + X` and select "System"
   - Click "Advanced system settings"
   - Click "Environment Variables"
   - Under "System variables", find "Path" and click "Edit"
   - Click "New" and add: `C:\flutter\bin` (or your Flutter path)
   - Click "OK" on all dialogs
   - **Restart your PowerShell/Command Prompt**

4. **Verify Installation:**
   ```powershell
   flutter --version
   flutter doctor
   ```

### Step 2: Enable Web Support

```powershell
flutter config --enable-web
```

### Step 3: Launch the App

Once Flutter is installed and in PATH:

```powershell
cd "D:\Booking App-Flutter"
flutter pub get
flutter run -d chrome
```

## Alternative: Use Batch File

After installing Flutter, you can simply double-click:
- `launch.bat` (in the project folder)

Or run:
```powershell
.\launch.bat
```

## Troubleshooting

### Flutter still not found after installation:
- Make sure you restarted your terminal/PowerShell after adding to PATH
- Verify the path is correct: `echo $env:PATH` (should include flutter\bin)
- Try using full path: `C:\flutter\bin\flutter.bat pub get`

### Chrome not found:
- Install Google Chrome browser
- Or use: `flutter run -d web-server` (opens in any browser)

### Web support issues:
```powershell
flutter config --enable-web
flutter doctor -v
```

## Quick Install (Using Chocolatey - if installed)

If you have Chocolatey package manager:
```powershell
choco install flutter
```

## Quick Install (Using Git - if installed)

```powershell
cd C:\
git clone https://github.com/flutter/flutter.git -b stable
# Then add C:\flutter\bin to PATH
```

---

**Need Help?** Check the official Flutter installation guide:
https://docs.flutter.dev/get-started/install/windows

