# Flutter Integration Testing Guide

Integration tests in Flutter are designed to test the app as a whole, running on a real device or emulator. Unlike unit tests (which test individual functions) or widget tests (which test individual widgets in a fake environment), integration tests spin up the full app and interact with it like a user would.

## 1. Concepts

- **Package**: We use the `integration_test` package, which is now part of the Flutter SDK.
- **Environment**: Runs on a real Android/iOS device, simulator, or emulator.
- **Speed**: Slower than unit/widget tests but provides higher confidence.
- **Finder**: USes `find` (same as widget tests) to locate elements.
- **Actions**: Uses `WidgetTester` to tap, scroll, enter text, etc.

## 1. Prerequisites

Before you begin, ensure you have:
- **Flutter SDK** installed and configured.
- **Connected Device** or **Emulator/Simulator** (check with `flutter devices`).
- **Project Open** in your IDE (VS Code / Android Studio).

## 2. Step-by-Step Setup

### Step 1: Add Dependency
Open `pubspec.yaml` and add `integration_test` under `dev_dependencies`.

```yaml
dev_dependencies:
  flutter_test:
    sdk: flutter
  integration_test:
    sdk: flutter
```
*Tip: Run `flutter pub get` after saving.*

### Step 2: Create Directory Structure
Create a folder named `integration_test` in your project root.

```
project_root/
  lib/
  test/
  integration_test/  <-- NEW FOLDER
```

### Step 3: Create Test File
Inside functionality `integration_test`, create a file named `app_test.dart`.

## 3. Writing a Test

Here is a full End-to-End (E2E) test example (`integration_test/app_test.dart`) that registers a user and books a seat.

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:theatre_booking_app/main.dart' as app;
import 'package:theatre_booking_app/widgets/seat_widget.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Full E2E Flow: Register -> Book Seat', (tester) async {
    // 1. App Startup
    app.main();
    await tester.pumpAndSettle();

    // 2. Navigate to Registration
    await tester.tap(find.text('Register'));
    await tester.pumpAndSettle();

    // 3. Fill Registration Form
    await tester.enterText(find.widgetWithText(TextFormField, 'Full Name'), 'John Doe');
    await tester.enterText(find.widgetWithText(TextFormField, 'Email'), 'john@example.com');
    await tester.enterText(find.widgetWithText(TextFormField, 'Phone Number'), '1234567890');
    await tester.pump();

    // 4. Submit Registration
    // Dismiss keyboard to ensure button is visible
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();

    final registerBtnFinder = find.widgetWithText(ElevatedButton, 'Register');
    await tester.ensureVisible(registerBtnFinder);
    await tester.tap(registerBtnFinder);
    await tester.pumpAndSettle();

    // 5. Verify Registration Success
    expect(find.text('Registration successful!'), findsOneWidget); 
    await tester.pumpAndSettle(const Duration(seconds: 2)); // Wait for snackbar
    
    // Verify logged in state
    expect(find.text('Logged in as:'), findsOneWidget);

    // 6. Navigate to Book Seats
    await tester.tap(find.text('Book Seats'));
    await tester.pumpAndSettle();

    // Wait for data to load (look for "SCREEN" text which appears only after loading)
    await tester.pump(const Duration(seconds: 2)); 
    expect(find.text('SCREEN'), findsOneWidget);

    // 7. Select a Seat (Target a specific available seat via Tooltip)
    final seatFinder = find.byTooltip('Available - Row 1, Seat 1');
    await tester.ensureVisible(seatFinder);
    await tester.tap(seatFinder);
    await tester.pumpAndSettle();

    // Verify we actually selected a seat
    expect(find.textContaining('Selected: 1 seat'), findsOneWidget);
    await tester.pumpAndSettle();

    // 8. Confirm Booking
    await tester.tap(find.text('Confirm Booking'));
    await tester.pumpAndSettle();

    // 9. Verify Success Dialog
    expect(find.text('Booking Successful!'), findsOneWidget);
    
    // 10. Close Dialog
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
  });
}
```

## 4. Running the Test

Yes! `integration_test` works on Android, iOS, and Web.

### iOS
1.  **Launch Simulator**:
    ```bash
    open -a Simulator
    ```
    (Or launch via Xcode > Open Developer Tool > Simulator).

2.  **Run Test**:
    ```bash
    # Run on currently open simulator
    flutter test integration_test/app_test.dart

    # Run on specific simulator (get ID from `flutter devices`)
    flutter test integration_test/app_test.dart -d <device_id> 
    ```

### Android
1.  **Launch Emulator**:
    List available emulators:
    ```bash
    flutter emulators
    ```
    Launch one:
    ```bash
    flutter emulators --launch <emulator_id>
    ```

2.  **Run Test**:
    ```bash
    flutter test integration_test/app_test.dart
    ```

### Web (Chrome)
Running on web requires `chromedriver` and the `flutter drive` command (as `flutter test` support for web is still evolving).

1.  **Create Driver Adapter**:
    Create a file `test_driver/integration_test.dart`:
    ```dart
    import 'package:integration_test/integration_test_driver.dart';
    Future<void> main() => integrationDriver();
    ```

2.  **Start ChromeDriver**:
    You need `chromedriver` running on port 4444.
    If you have npm:
    ```bash
    npx -y chromedriver --port=4444
    ```
    (Or download it manually and run `chromedriver --port=4444`).

3.  **Run the Test**:
    In a separate terminal:
    ```bash
    flutter drive \
      --driver=test_driver/integration_test.dart \
      --target=integration_test/app_test.dart \
      -d chrome
    ```

**Note**: For headless testing (CI/CD), `integration_test` is highly effective on all three platforms.

## 5. Configuration (Optional)

You can configure execution using `integration_test` in `build.yaml` or just CLI args.
Common CLI args:
- `--profile`: Run in profile mode (recommended for performance testing).
- `--release`: Run in release mode.
- `--no-pub`: Skip `pub get` (faster).

## 6. Common Issues & Troubleshooting

- **"No device found"**: Ensure your simulator is open or device connected. Run `flutter devices`.
- **"Gray Screen / Hanging"**: Ensure you call `IntegrationTestWidgetsFlutterBinding.ensureInitialized()` at the start.
- **"RenderFlex Overflows in Test"**: If your app works on real devices but overflows in tests (e.g. narrow default test window), you can set the virtual surface size in your test:
  ```dart
  await tester.binding.setSurfaceSize(const Size(1200, 1000));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  ```

## Summary & Verification

This test script has been **verified** to work on:
-   **Web (Chrome)**: Using `flutter drive` & `chromedriver`.
-   **iOS (Simulator)**: Using `flutter test` directly.
-   **Android (Emulator)**: Using `flutter test` directly.

The `integration_test` package allows you to write the test logic once and run it everywhere with platform-specific commands.
