import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'widgets/screens/login_screen.dart';
import 'widgets/screens/home_screen.dart';

late SharedPreferences prefs;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  prefs = await SharedPreferences.getInstance();

  bool isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
  String username = prefs.getString('username') ?? "";
  String email = prefs.getString('email') ?? "";

  runApp(MyApp(isLoggedIn: isLoggedIn, username: username, email: email));
}

class MyApp extends StatelessWidget {
  final bool isLoggedIn;
  final String username;
  final String email;

  const MyApp({
    super.key,
    required this.isLoggedIn,
    required this.username,
    required this.email,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Login App',
      theme: ThemeData(useMaterial3: true),
      home: isLoggedIn ? HomeScreen() : LoginScreen(),
    );
  }
}
