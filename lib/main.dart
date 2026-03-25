import 'package:flutter/material.dart';
import 'services/notification_services.dart'; 
import 'widgets/screens/login_screen.dart';
import 'widgets/screens/home_screen.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await NotificationService.init((payload) {
    if (payload != null) {
      List<String> data = payload.split('|');
      String screen = data[0]; 
      String username = data[1];
      String email = data[2];

      if (screen == 'home') {
        navigatorKey.currentState?.pushAndRemoveUntil(
          MaterialPageRoute(
            builder: (context) => HomeScreen(username: username, email: email, initialIndex: 0)
          ),
          (route) => false,
        );
      } else if (screen == 'profile') {
        navigatorKey.currentState?.pushAndRemoveUntil(
          MaterialPageRoute(
            builder: (context) => HomeScreen(username: username, email: email, initialIndex: 1)
          ),
          (route) => false,
        );
      }
    }
  });

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey, 
      debugShowCheckedModeBanner: false,
      home: LoginScreen(),
    );
  }
}
