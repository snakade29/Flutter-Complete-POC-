# Flutter Setup Guide for macOS (Ultimate Edition)

This guide will help you set up Flutter on your Mac to build for **Android, iOS, Web, and Desktop**.

## 🚀 Prerequisites

Ensure you have the following installed (these are standard on most dev Macs):
- **Git**: `git --version`
- **Curl**: `curl --version`
- **Homebrew**: The missing package manager for macOS.
  ```bash
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  ```

---

## 🛠 Step 1: Install Flutter SDK

We recommend using Homebrew for the easiest installation and management.

1.  **Install Flutter:**
    ```bash
    brew install --cask flutter
    ```

2.  **Verify Installation:**
    ```bash
    flutter --version
    ```

---

## 📱 Step 2: Platform Configuration

### 🍎 iOS Setup (iPhone & iPad)

Required to build apps for iOS.

1.  **Install Xcode:**
    Download [Xcode from the Mac App Store](https://apps.apple.com/us/app/xcode/id497799835).

2.  **Configure Command Line Tools:**
    ```bash
    sudo xcode-select --switch /Applications/Xcode.app/Contents/Developer
    sudo xcodebuild -runFirstLaunch
    ```

3.  **Install CocoaPods:**
    Dependencies manager for iOS projects.
    ```bash
    brew install cocoapods
    ```

### 🤖 Android Setup

1.  **Install Android Studio:**
    Download from [developer.android.com](https://developer.android.com/studio).

2.  **Install SDK Command-line Tools:**
    - Open Android Studio > **Settings/Preferences** > **Languages & Frameworks** > **Android SDK**.
    - Click **SDK Tools** tab.
    - Check **Android SDK Command-line Tools**.
    - Click **Apply**.

3.  **Accept Licenses:**
    ```bash
    yes | flutter doctor --android-licenses
    ```

### 🖥️ Native Desktop & Web

Enable support for these platforms (usually on by default):

```bash
flutter config --enable-macos-desktop
flutter config --enable-web
```

---

## ✅ Step 3: Verify Setup

Run the doctor to ensure all systems are go:

```bash
flutter doctor
```

**Expected Output:** All checks should have a setup [✓].

---

## 🏃‍♂️ Step 4: Running the App

Navigate to the project directory:
```bash
cd "path/to/project"
```

Install dependencies:
```bash
flutter pub get
```

### Run Commands

| Platform | Command |
| :--- | :--- |
| **iOS Simulator** | `open -a Simulator && flutter run` |
| **Android Emulator** | Start emulator in Android Studio -> `flutter run` |
| **macOS Desktop** | `flutter run -d macos` |
| **Google Chrome** | `flutter run -d chrome` |

---

## ❓ Troubleshooting Common Issues

### "CocoaPods not installed"
Run:
```bash
brew link --overwrite cocoapods
```

### "Android license status unknown"
Run:
```bash
flutter doctor --android-licenses
```

---

## 🧪 Step 5: Test Automation Setup

If you plan to run the included **Web Automation Tests**, you need to install Node.js dependencies.

1.  **Navigate to web automation directory:**
    ```bash
    cd web_automation
    ```

2.  **Install Dependencies & Chrome:**
    ```bash
    npm install
    npx puppeteer browsers install chrome
    ```

Now you are ready to follow the test instructions in [README.md](README.md).