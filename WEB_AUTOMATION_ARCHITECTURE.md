# 🌐 Unified Web Automation Architecture (The "White Box" Approach)

This document explains the architecture used to enable **Autopilot-compatible automation on Flutter Web**.

---

## 🧐 Prerequisite: "Do I need the App Source Code?"

### **YES. Absolutely.**
You **cannot** automate Flutter Web using this method without access to the source code.

### Why?
1.  **Flutter Web is a Black Box:** The compiled web app is just a `<canvas>` tag. External tools cannot see buttons, text, or fields.
2.  **We need a "Hook":** To drive the app, we must write a small piece of Dart code (`AutomationController`) *inside* the app to listen for commands.
3.  **No "Zero-Touch" Solution:** Unlike Selenium/Appium for HTML websites, there is no generic tool that can "just work" on any compiled Flutter Web app without these internal hooks.

**Verdict:** You need the codebase to add the `lib/automation` layer. You do NOT need to change your business logic, but you DO need to add the automation harness.

---

## 🏗️ Architecture Overview

The system consists of 3 layers:

### 1. The "Brain" (Flutter Internal)
**File:** `lib/automation/automation_controller.dart`
This is the **ONLY** part that changes per app. It connects the generic commands to your specific app logic.
- **Input:** "Login"
- **Logic:** Calls `BookingProvider.loginUser()`

### 2. The "Bridge" (Dart-to-JS)
**File:** `lib/automation/web_bridge.dart`
This exposes the "Brain" to the browser window so JavaScript can call it.
- **Code:** `js.context['__AUTOPILOT__']['login'] = ...`

### 3. The "Driver" (Node.js)
**File:** `web_automation/server.js`
This is **Generic**. It doesn't know about your app. It just launches Chrome and calls `window.__AUTOPILOT__` methods.

---

## 🚦 How to Run the Automation (Systematic Guide)

Follow these steps to run the test suite.

### Step 1: Launch the Flutter Web App (Port 5001)
We run a special build (`main_automation.dart`) that contains the automation bridge.

**Terminal 1:**
```bash
flutter run -d chrome --web-port 5001 -t lib/main_automation.dart
```
*Wait until the browser opens and the app is loaded.*

### Step 2: Start the Bridge Server
This Node.js server acts as the API Gateway. It connects to the Chrome instance.

**Terminal 2:**
```bash
cd web_automation
npm install # Only first time
node server.js
```
*Output should say:* `🤖 Unified Automation Server running on http://localhost:8081`

### Step 3: Run the Test Script
This is the client-facing test that talks to the API (Platform Agnostic).

**Terminal 3:**
```bash
cd web_automation
node test_unified.js
```

---

## 🚀 Implementation Steps for a New App

If you have another Flutter app, follow this checklist to port the automation:

### 1. Copy Files
Copy the `lib/automation/` folder and `lib/main_automation.dart` into your new project.

### 2. Update the Controller
Open `lib/automation/automation_controller.dart`.
**Action:** Rewrite the methods (`navigate`, `login`, `getState`) to call *your* app's specific providers/blocs.

```dart
// Example Change for a new app
void login(String user) {
   // Old App: BookingProvider.login(user)
   // New App: FirebaseAuth.instance.signIn(user)
}
```

### 3. Update the Entry Point
Open `lib/main_automation.dart`.
**Action:** Change `home: const HomeScreen()` to your new app's root widget.

### 4. Run!
Use the commands in the "How to Run" section above. The Node.js server (`web_automation/`) typically needs **NO changes**.
