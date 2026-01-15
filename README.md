# Theatre Booking App - Flutter (Multi-Platform)

A Flutter application for theatre seat reservations with local storage. Runs on **Web, Android, macOS, Windows, and Linux**. This is a demo application designed for demonstration purposes.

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

## Getting Started

### Prerequisites

**For Web:**
- Chrome or any modern web browser

**For Android:**
- Android Studio with Android SDK
- Android emulator or physical device

**For Desktop:**
- **macOS:** Xcode & CocoaPods
  - Install CocoaPods via Homebrew: `brew install cocoapods` (Recommended)
  - OR via Gem: `sudo gem install cocoapods`
- **Windows:** Visual Studio 2022 with C++ desktop development workload
- **Linux:** Clang, CMake, GTK development headers, Ninja build system

### Installation

1. Clone or navigate to this directory:
   ```bash
   cd "D:\Booking App-Flutter"
   ```

2. Install dependencies:
   ```bash
   flutter pub get
   ```

3. Run the app:


   **On Web:**
   ```bash
   flutter run -d chrome
   ```

   **On Android:**
   ```bash
   ./launch_android.sh
   # OR
   flutter run
   ```

   **On Desktop:**
   ```bash
   # macOS
   flutter run -d macos

   # Windows
   flutter run -d windows

   # Linux
   flutter run -d linux
   ```
   
   📚 **See [QUICK_START_ANDROID.md](QUICK_START_ANDROID.md) for detailed Android setup**

## Project Structure

```
lib/
├── main.dart                 # App entry point
├── models/
│   ├── seat.dart            # Seat model with status
│   └── user.dart            # User model
├── providers/
│   └── booking_provider.dart # State management
├── screens/
│   ├── home_screen.dart     # Main home screen
│   ├── registration_screen.dart # User registration
│   └── seat_selection_screen.dart # Seat booking interface
├── services/
│   └── storage_service.dart # JSON storage service
└── widgets/
    ├── seat_widget.dart     # Individual seat widget
    ├── legend_widget.dart   # Seat status legend
    └── user_info_card.dart  # User info display
```

## Usage

1. **Home Screen**: Start by viewing available options
2. **Register/Login** (Optional): Create an account or login with existing credentials
3. **Book Seats**: Select available seats from the visual map
4. **Confirm Booking**: Complete your reservation (guests can enter name during booking)

## Seat Status

- 🟢 **Green**: Available for booking
- 🔵 **Blue**: Currently selected
- 🔴 **Red**: Already reserved
- 🟠 **Orange**: Reserved for handicapped
- ⚫ **Grey**: Blocked/Not available

## Data Storage

All data is stored locally using SharedPreferences (works on both web and Android):
- Seat configurations and reservations
- User registrations
- Booking history

## Platform Support

This app runs on:
- ✅ **Web** - Chrome, Firefox, Safari, Edge
- ✅ **Android** - Phones, tablets, emulators
- ✅ **Desktop** - macOS, Windows, Linux

### General Documentation
| File | Description |
|------|-------------|
| [README.md](./README.md) | Main project readme |
| [QUICK_START.md](./QUICK_START.md) | Original quick start |

---

## 🤖 Autopilot Automation Testing

This project supports **black-box UI automation** using the [Autopilot](https://github.com/ajinasokan/autopilot) library. This allows you to write test scripts in any language (like JavaScript/Node.js) that drive the Flutter app externally.

### ⚠️ Platform Support
- **Supported:** ✅ Android, ✅ Desktop (macOS, Windows, Linux)
- **Not Supported:** ❌ Web

#### ❓ Why not Web?
Autopilot relies on `dart:io` to create a local HTTP server (`HttpServer.bind`) inside the app to receive automation commands.
- **Flutter Web** apps run in a browser sandbox and do not support `dart:io` (they use `dart:html` or `package:web`).
- Browsers do not allow a web page to host a raw TCP/HTTP server that can be accessed externally in this way.
- Therefore, the automation server cannot start on the Web platform.

### 1. Prerequisites
- **Node.js** (for running the test script)
- **Flutter SDK**

### 2. How to Run Tests

#### Step 1: Launch the App in Test Mode
You must run the app using the special `lib/main_test.dart` entry point. This wraps your app with the Autopilot server.

**For Desktop (macOS):**
```bash
flutter run -t lib/main_test.dart -d macos
```

**For Android:**
1. Run the app:
   ```bash
   flutter run -t lib/main_test.dart
   ```
2. **Crucial:** Forward the port so your computer can talk to the emulator:
   ```bash
   adb forward tcp:8080 tcp:8080
   ```

#### Step 2: Run the Automation Script
Open a new terminal window:
```bash
cd test_driver
npm install
node autopilot_test.js
```

### 3. How It Works (Deep Dive) 🧠

Use this knowledge to write your own tests!

#### The Concept
Autopilot works by running a small **HTTP Server** *inside* your Flutter app running in debug/profile mode. This server exposes your app's UI elements as a JSON API.

1.  **The Server (`lib/main_test.dart`):**
    We wrap the app in an `Autopilot` widget:
    ```dart
    runApp(Autopilot(child: MyApp()));
    ```
    This starts a local server on port `8080`.

2.  **The Client (`test_driver/autopilot_test.js`):**
    Your test script sends HTTP requests to `http://localhost:8080` to perform actions.

#### API Endpoints
-   **GET /texts**: Returns a list of all visible text widgets, including their position and size.
    -   *Usage:* check if "Welcome" is visible.
-   **GET /editables**: Returns a list of all editable text fields (TextFields).
    -   *Usage:* Find coordinates to tap on a text field.
-   **GET /tap?text=Register**: Finds a widget with text "Register" and taps its center.
-   **GET /tap?x=100&y=200**: Taps at specific screen coordinates.
-   **GET /type?text=Hello**: Types text into the *currently focused* input field.
-   **DELETE /keyboard**: Hides the software keyboard.

#### Writing a Test (Step-by-Step)
Here is the logic used in our `autopilot_test.js`:

1.  **Navigate:**
    We send `GET /tap?text=Register`. Autopilot finds the text "Register" in the widget tree, calculates its screen position, and simulates a tap event.

2.  **Find Fields:**
    We call `GET /editables`. Autopilot scans the tree for `EditableText` widgets and returns their coordinates.
    *Why?* Tapping the label "Full Name" doesn't always focus the field. Tapping the field itself is more reliable.

3.  **Input Data:**
    -   **Tap:** `GET /tap?x=...&y=...` (using coordinates from step 2) to focus the field.
    -   **Type:** `GET /type?text=John` to send key events.
    -   **Hide Keyboard:** `DELETE /keyboard` to ensure the "Submit" button isn't covered.

4.  **Verify:**
    We check for success by asserting that we are back on the home screen (e.g., checking for specific home screen text).

### 4. Debugging Tools (`debug_screen.js`) 🛠️

We have included a helper script `test_driver/debug_screen.js` to make writing tests easier.

**Why is it there?**
When writing automation scripts, you often need to know:
- The exact text string of a widget (to tap it).
- The `x, y` coordinates of a text field (to focus/type in it).

**How to use it:**
1. Run the app in test mode.
2. Run the debug script:
   ```bash
   node test_driver/debug_screen.js
   ```

**What it does:**
It prints a JSON dump of the current screen's state, including:
- All visible **Text** widgets.
- All **Editable** fields with their screen positions.

Use this output to find the correct selectors for your `autopilot_test.js` script!

## Android Documentation

For complete Android setup instructions:
- 📱 **[QUICK_START_ANDROID.md](QUICK_START_ANDROID.md)** - Quick start guide with automated script
- 📚 **[ANDROID_SETUP.md](ANDROID_SETUP.md)** - Complete setup guide from scratch with troubleshooting

## Notes

- This is a **demo application** and not intended for production use
- Data is stored locally and will be cleared if app data is cleared
- No backend server or database is required
- Perfect for demonstrations and learning purposes

## License

This project is provided as-is for demonstration purposes.

