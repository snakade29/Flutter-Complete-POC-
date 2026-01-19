import 'dart:js' as js;
import 'automation_controller.dart';

// This function exposes the Dart methods to the browser's "window.__AUTOPILOT__" object
void exposeAutomationApi() {
  print('🌐 Exposing Automation API to Window via dart:js');
  
  js.context['__AUTOPILOT__'] = js.JsObject.jsify({
    
    // Auth: Register (Maps to POST /automation/auth/register)
    'register': (String name, String email, String phone) {
      AutomationController.instance.register(name, email, phone);
    },

    // Navigation (Maps to POST /automation/navigation/go)
    'navigate': (String route) {
      AutomationController.instance.navigate(route);
    },

    // State (Maps to GET /automation/state)
    'getState': () {
      final state = AutomationController.instance.getState();
      return js.JsObject.jsify(state); 
    },

    // Action: Select Seat (Maps to POST /automation/action)
    'selectSeat': (int row, int number) {
      AutomationController.instance.selectSeat(row, number);
    }
  });
}
