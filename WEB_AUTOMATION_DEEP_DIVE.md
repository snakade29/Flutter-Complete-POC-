# 🌐 Web Automation Architecture Deep Dive

## Executive Summary
This document explains the technical implementation of the "Unified Bridge" automation architecture used for the Flutter Web application. Unlike traditional web automation (Selenium/Cypress) which relies on brittle CSS/XPath selectors, this architecture uses a **Direct API Injection** strategy to control the Flutter internal state directly from the browser's JavaScript context.

---

## 🆚 Architecture Comparison: Web vs. Native

It is critical to understand why Web requires a different entry point than mobile/desktop.

### 📱 Native Automation (`main_test.dart`)
*   **Platforms:** Android, iOS, Windows, macOS, Linux.
*   **Mechanism:** Uses the `autopilot` package to start a raw **HTTP Server** (Port 8080) *inside* the Dart VM running the app.
*   **Communication:** The test script sends HTTP requests directly to the app (e.g., `POST /tap`).
*   **Browser Limitation:** Browsers (Chrome) **block** web pages from opening raw TCP ports due to sandboxing (CORS/Security). You cannot run an HTTP server inside a web page.

### 🌐 Web Automation (`main_automation.dart`)
*   **Platforms:** Chrome, Edge, Safari.
*   **Mechanism:** Does **not** start a server. Instead, uses `dart:js` (Interop) to expose Dart functions to the global `window` object.
*   **Communication:** The test script talks to a "Bridge Server" (Node.js), which uses Puppeteer to call `window.__AUTOPILOT__.functionName()`.
*   **Key Concept:** The "Bridge" translates HTTP requests (from the test) into JavaScript execution (in the browser).

| Feature | Native (`main_test.dart`) | Web (`main_automation.dart`) |
| :--- | :--- | :--- |
| **Connectivity** | App hosts HTTP Server | App exposes JS API (`window.__AUTOPILOT__`) |
| **Driver** | Direct HTTP connection | Puppeteer Bridge |
| **Sandboxing** | No (Full OS Access) | Yes (Browser Sandbox) |

---

## 🏗️ High-Level Architecture (Web)

The system consists of three distinct components communicating across boundaries.

```mermaid
sequenceDiagram
    participant Client as Test Script (Node.js)
    participant Server as Bridge Server (Express)
    participant Browser as Chrome (Flutter App)
    participant Dart as Dart Controller

    Note over Client, Server: HTTP JSON Request
    Client->>Server: POST /auth/register
    
    Note over Server, Browser: Puppeteer Protocol
    Server->>Browser: page.evaluate(window.__AUTOPILOT__)
    
    Note over Browser, Dart: JS Interop
    Browser->>Dart: Calls register()
    
    activate Dart
    Dart->>Dart: Updates App State
    Dart-->>Browser: Returns values
    deactivate Dart
    
    Browser-->>Server: Returns execution result
    Server-->>Client: 200 OK Response
```

---

## 🧩 Component Breakdown

### 1. The App Host (Flutter Side)
*   **Files**: `lib/main_automation.dart`, `lib/automation/web_bridge.dart`
*   **Role**: Exposes the internal Dart logic to the outside world.
*   **Key Mechanism**: `dart:js`
*   **How it works**:
    When the app starts in automation mode, it calls `exposeAutomationApi()`. This creates a global JavaScript object `window.__AUTOPILOT__` on the browser window.
    ```dart
    // lib/automation/web_bridge.dart
    js.context['__AUTOPILOT__'] = js.JsObject.jsify({
      'register': (String n, String e, String p) {
         // Calls internal Dart Controller directly!
         AutomationController.instance.register(n, e, p);
      }
    });
    ```
    *Result*: You can now open Chrome DevTools and type `window.__AUTOPILOT__.register(...)` to drive the app manually.

### 2. The Bridge Server (Driver Side)
*   **File**: `web_automation/server.js`
*   **Role**: The "Hands" that manipulate the browser.
*   **Key Dependencies**: `express` (API), `puppeteer` (Browser Control)
*   **Why it's needed**:
    Browser sandboxing prevents a test script from magically reaching into a Chrome tab and executing code. Puppeteer (running over DevTools Protocol) bridges this gap.
*   **How it works**:
    It starts an HTTP Server (Port 8081). When it receives a command, it uses Puppeteer to "evaluate" JavaScript inside the Context of the running page.
    ```javascript
    // web_automation/server.js
    app.post('/automation/auth/register', async (req, res) => {
        // Inject JS into the browser page
        await page.evaluate((data) => {
            // Call the function exposed by Flutter in Step 1
            window.__AUTOPILOT__.register(data.name, ...);
        }, req.body);
        res.json({ success: true });
    });
    ```

### 3. The Test Client (Test Scripts)
*   **File**: `web_automation/test_unified.js`
*   **Role**: The "Brain" that defines the test logic.
*   **Key Dependencies**: `axios` (HTTP Client)
*   **Philosophy**: "Platform Agnostic".
*   **How it works**:
    The test script implies NO knowledge of HTML, CSS, or Flutter Widgets. It only speaks in "Business Actions".
    ```javascript
    // web_automation/test_unified.js
    // Look Ma, no Selectors!
    await api.post('/automation/auth/register', { name: "Tester" });
    await api.post('/automation/action/select-seat', { row: 1, number: 1 });
    ```

---

## 🚀 Why This Approach? (vs Selenium/Appium)

| Feature | ❌ Traditional (Selenium) | ✅ Unified Bridge (This Project) |
| :--- | :--- | :--- |
| **Stability** | **Brittle**. Relying on `div > span:nth-child(3)` breaks whenever UI changes. | **Rock Solid**. Relies on stable API contracts (`register`, `selectSeat`). UI changes don't break tests. |
| **Canvas Handling** | **Impossible**. Selenium sees Flutter Web as one giant `<canvas>` tag. It cannot see inside. | **Native**. We bypass the canvas and talk directly to the Dart Logic controlling the canvas. |
| **Speed** | **Slow**. Waiting for elements to appear, animations to finish. | **Instant**. State changes happen immediately in memory. |
| **Cross-Platform** | **Hard**. Web XPaths != Mobile key IDs. | **Unified**. The JSON API (`/auth/register`) can be identical for Web, iOS, and Android backends. |

## 🛠️ Folder Structure Reference

```text
/
├── lib/
│   ├── main_automation.dart     <-- ENTRY POINT (Web)
│   └── automation/
│       ├── web_bridge.dart      <-- EXPOSES JS API
│       └── automation_controller.dart <-- INTERNAL LOGIC
│
├── web_automation/              <-- SEPARATE NODE PROJECT
│   ├── server.js                <-- BRIDGE SERVER
│   └── test_unified.js          <-- TEST SCRIPT
```

---

## 🏁 Summary for Leadership

1.  **Problem**: Flutter Web renders to a Canvas, making standard tools (Selenium/Cypress) useless because they cannot "see" buttons or text.
2.  **Solution**: We built a "Backdoor" into the app (`window.__AUTOPILOT__`).
3.  **Result**: Our tests are **faster**, **flakier-free**, and **future-proof**. We test the *Application Logic*, not the *Rendering implementation*.
