import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:theatre_booking_app/main.dart' as app;
import 'package:theatre_booking_app/widgets/seat_widget.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Full E2E Flow: Register -> Book Seat', (tester) async {
    // Set a wider surface size to prevent overflow on row/wrap layout
  //  await tester.binding.setSurfaceSize(const Size(1200, 800));
    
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
    await tester.pump(); // Keyboard might animate

    // 4. Submit Registration
    // Dismiss keyboard to ensure button is visible and snackbar isn't covered
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();

    final registerBtnFinder = find.widgetWithText(ElevatedButton, 'Register');
    await tester.ensureVisible(registerBtnFinder);
    await tester.tap(registerBtnFinder);
    await tester.pumpAndSettle();

    // 5. Verify Registration Success
    expect(find.text('Registration successful!'), findsOneWidget); 
    // Wait for snackbar or navigation to settle
    await tester.pumpAndSettle(const Duration(seconds: 2)); 
    
    // Verify we are back on Home and logged in (check UserInfoCard)
    expect(find.text('Logged in as:'), findsOneWidget);
    expect(find.text('John Doe'), findsOneWidget);

    // 6. Navigate to Book Seats
    await tester.tap(find.text('Book Seats'));
    await tester.pumpAndSettle();

    // Wait for data to load (look for "SCREEN" text which appears only after loading)
    await tester.pump(const Duration(seconds: 2)); // Give explicit time for SharedPrefs
    expect(find.text('SCREEN'), findsOneWidget);

    // 7. Select a Seat (Target a specific available seat via Tooltip)
    final seatFinder = find.byTooltip('Available - Row 1, Seat 1');
    await tester.ensureVisible(seatFinder);
    await tester.tap(seatFinder);
    await tester.pumpAndSettle();

    // Verify we actually selected a seat
    expect(find.textContaining('Selected: 1 seat'), findsOneWidget);

    // 8. Confirm Booking
    final confirmBtnFinder = find.text('Confirm Booking');
    await tester.ensureVisible(confirmBtnFinder);
    await tester.tap(confirmBtnFinder);
    await tester.pumpAndSettle();

    // 9. Verify Success Dialog
    expect(find.text('Booking Successful!'), findsOneWidget);
    
    // 10. Close Dialog
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    // Verify seat is cleared or we are back to selection state (Optional check)
    // For now, passing here means success.
  });
}
