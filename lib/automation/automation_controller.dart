import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:theatre_booking_app/providers/booking_provider.dart';
import 'package:theatre_booking_app/screens/home_screen.dart';
import 'package:theatre_booking_app/screens/registration_screen.dart';
import 'package:theatre_booking_app/screens/seat_selection_screen.dart';

class AutomationController {
  static final AutomationController instance = AutomationController._();
  
  AutomationController._();

  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  BuildContext? get _context => navigatorKey.currentContext;

  BookingProvider get _provider {
    if (_context == null) throw Exception('App not initialized (No Context)');
    return Provider.of<BookingProvider>(_context!, listen: false);
  }

  // Auth: Register User
  Future<void> register(String name, String email, String phone) async {
    print('🤖 Automation: Registering user $name');
    await _provider.registerUser(name, email, phone);
  }

  // Navigation
  void navigate(String route) {
    print('🤖 Automation: Navigating to $route');
    final nav = navigatorKey.currentState!;
    
    // Clear stack and go to Home first to reset
    nav.popUntil((route) => route.isFirst);

    if (route == '/register') {
      nav.push(MaterialPageRoute(builder: (_) => const RegistrationScreen()));
    } else if (route == '/book') {
      nav.push(MaterialPageRoute(builder: (_) => const SeatSelectionScreen()));
    } else if (route == '/home') {
      // Already popped to first
    }
  }

  // State Inspection
  Map<String, dynamic> getState() {
    return {
      "isLoggedIn": _provider.isLoggedIn,
      "userName": _provider.currentUser?.name,
      "email": _provider.currentUser?.email,
      "selectedSeatsCount": _provider.selectedSeats.length,
      "totalUsers": _provider.users.length,
    };
  }

  // Action: Select Seat (by index for simplicity in automation)
  void selectSeat(int rowIndex, int seatIndex) {
     print('🤖 Automation: Selecting seat $rowIndex-$seatIndex');
     // Logic to find seat would go here, for now let's just use the provider 
     // if we expose a direct way to find seats. 
     // For this MVP, let's assume we just want to verify state or nav.
     // But to be "Autopilot Compatible" we usually send actions.
     
     // Let's implement a simple "toggle random seat" or "select first available"
     // accessing _provider.seats
     final seat = _provider.seats.firstWhere(
       (s) => s.row == rowIndex && s.number == seatIndex && s.isAvailable,
       orElse: () => throw Exception('Seat $rowIndex-$seatIndex not available')
     );
     _provider.toggleSeatSelection(seat);
  }
}
