# Theatre Booking App - Flutter (Multi-Platform)

A Flutter application for theatre seat reservations with local storage. Runs on **Web, Android, iOS, macOS, Windows, and Linux**. This is a demo application designed for demonstration purposes.

## Features

- **Optional User Registration & Login**: Users can register, login, or book as guests
- **Visual Seat Selection**: Interactive seat map showing:
  - Available seats (green)
  - Selected seats (blue)
  - Reserved seats (red)
  - Handicapped reserved seats (orange)
  - Blocked seats (grey)
- **Local Storage**: All data is stored locally using JSON (SharedPreferences)
- **No Backend Required**: Everything runs client-side
- **Modern UI**: Beautiful Material Design 3 interface

---

## Installation & Setup

**setup Guide for macOS Users:** [Read SETUP_GUIDE_MACOS.md](SETUP_GUIDE_MACOS.md)


1. Clone or navigate to this directory:
   ```bash
   cd "D:\Booking App-Flutter"
   ```

2. Install dependencies:
   ```bash
   flutter pub get
   ```

---

## Project Structure

### Main Project (`lib/`)
```
lib/
├── main.dart                 # Standard App Entry (All Platforms)
├── models/                   # Data Models
├── screens/                  # UI Screens
└── widgets/                  # Reusable Widgets

# Mobile / Desktop Automation Files
├── main_test.dart            # Automation Entry Point (Start here for Android/iOS/Desktop)

# Web Automation Files
├── main_automation.dart      # Web Automation Entry Point (Start here for Chrome)
└── automation/               # Web-specific Bridge Logic & Controller
```

### Automation Scripts

#### 1. Mobile & Desktop (`test_driver/`)
Scripts for running tests on Android, iOS, macOS, Windows, and Linux.
```
test_driver/
├── autopilot_test.js         # The Test Script (Node.js)
├── debug_screen.js           # Helper to inspect widget tree
└── utils.js                  # Helper functions
```

#### 2. Web / Chrome (`web_automation/`)
Dedicated Node.js project for controlling Chrome via Puppeteer.
```
web_automation/
├── server.js                 # Bridge Server (Connects Puppeteer to Flutter)
├── test_unified.js           # The Test Script (Likely similar to autopilot_test.js)
└── package.json              # Dependencies
```

---

## 🚀 Running the Application (Standard Mode)

Check this section if you just want to run and use the app manually.

| Platform | Command | Notes |
| :--- | :--- | :--- |
| **📱 Android** | `flutter run` | Requires Emulator or Device. |
| **🍎 iOS** | `flutter run -d "iPhone 16 Pro"` | Use `flutter devices` to find name. |
| **🖥️ Desktop** | `flutter run -d macos` | Runs natively on your Mac. |
| **🌐 Web** | `flutter run -d chrome` | Opens in Chrome browser. |

*Note: Replace `macos` with `windows` or `linux` if you are on those OSs.*

---

## 🧪 Running Automated Tests

Run these commands if you want to execute the **Autopilot Automation Scripts**.

### 1. Native Automation (Android, iOS, Desktop)

**Architecture**: The Node.js script talks directly to an HTTP server running inside the Flutter app (Port 8080).

**Step 1: Launch App in Test Mode**
| Platform | Command | Special Setup |
| :--- | :--- | :--- |
| **Android** | `flutter run -t lib/main_test.dart` | Run `adb forward tcp:8080 tcp:8080` in a new terminal. |
| **iOS** | `flutter run -d "iPhone 16 Pro" -t lib/main_test.dart` | Run `iproxy 8080 8080` (Physical Device only). |
| **Desktop** | `flutter run -d macos -t lib/main_test.dart` | None required. |

**Step 2: Run the Test Script**
Open a **new terminal** window and run:
```bash
cd test_driver
npm install # First time only
node autopilot_test.js
```

📚 **See [QUICK_START_IOS.md](QUICK_START_IOS.md) for detailed iOS setup**
📚 **See [QUICK_START_ANDROID.md](QUICK_START_ANDROID.md) for detailed Android setup**

---

### 2. Web Automation (Chrome)

**Architecture**: The Node.js script talks to a "Bridge Server", which uses Puppeteer to control the Chrome browser.

**Required Steps (Must run in order):**

| Step | Scope | Command | Description |
| :--- | :--- | :--- | :--- |
| **0. Setup** | Terminal 2 | `cd web_automation && npm install && npx puppeteer browsers install chrome` | Installs dependencies & Chrome for Puppeteer. (Run once) |
| **1. Host App** | Terminal 1 | `flutter run -d chrome --web-port 5001 -t lib/main_automation.dart` | Runs Flutter App on Port 5001. |
| **2. Bridge** | Terminal 2 | `cd web_automation && node server.js` | Starts Puppeteer Bridge on Port 8081. |
| **3. Run Test** | Terminal 3 | ` cd web_automation&& node test_unified.js` | Runs the test client. |

---

## 📝 How to Write Autopilot Tests

Writing tests because you don't need to believe in the Flutter widget tree. You only interact with what you see.

### 1. The Concept
Your test script is just a client sending JSON commands to the app.
- **You send:** "Tap the button with text 'Login'"
- **App replies:** "Done"

### 2. Workflow
Follow these steps to write a new test case:

**Step 1: Inspect the Screen**
Run your app in test mode (`lib/main_test.dart`) and use the debug script to see what Autopilot sees.
```bash
node test_driver/debug_screen.js
```
*Output Example:*
```json
{ "text": "Submit", "position": { "left": 100, "top": 500 } }
```

**Step 2: Write the Script**
Create a new file (e.g., `test_driver/my_new_test.js`) and use the API helpers.

```javascript
const { tap, typeText, get } = require('./utils');

async function myTest() {
    // 1. Find text and tap
    await tap({ text: 'Submit' });

    // 2. Find text field by coordinates (from debug_screen.js) and type
    await tap({ x: 100, y: 500 });
    await typeText('Hello World');

    // 3. Verify result
    const texts = await get('/texts');
    if (texts.find(t => t.text === 'Success')) {
        console.log('Test Passed!');
    }
}
myTest();
```

**Step 3: Run It**
```bash
node test_driver/my_new_test.js
```

---

## 🛠️ Developer Tools

### Running Flutter DevTools

Flutter DevTools is a suite of performance and debugging tools for Dart and Flutter. It is bundled with the Flutter SDK.

To start DevTools:
```bash
dart devtools
```
This will launch the DevTools server and open the interface in your default browser.

---

## 🧠 How It Works (Deep Dive)

### Why Two Entry Points?
-   **`main.dart`**: Your standard app entry point. purely for users.
-   **`main_test.dart`**: This wraps your entire app in an `Autopilot` widget.
    ```dart
    runApp(Autopilot(child: MyApp()));
    ```
    This widget starts a hidden HTTP server on `localhost:8080`. When it receives a request like `/tap?text=Login`, it searches the Flutter Element Tree, finds the widget, and performs a hit test simulation.

---

## License

This project is provided as-is for demonstration purposes.