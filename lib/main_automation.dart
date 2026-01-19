import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:theatre_booking_app/providers/booking_provider.dart';
import 'package:theatre_booking_app/screens/home_screen.dart';
import 'automation/automation_controller.dart';
import 'automation/web_bridge.dart';

void main() {
  // 1. Expose the API to the browser window
  exposeAutomationApi();
  
  // 2. Run the app with the Automation Controller's navigator key
  runApp(const AutomationApp());
}

class AutomationApp extends StatelessWidget {
  const AutomationApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => BookingProvider()..loadData(),
      child: MaterialApp(
        navigatorKey: AutomationController.instance.navigatorKey, // 🔑 The Magic Key
        title: 'Theatre Booking App (Automation Mode)',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.deepPurple,
            brightness: Brightness.light,
          ),
          useMaterial3: true,
        ),
        home: const HomeScreen(),
      ),
    );
  }
}
