import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'widgets/screens/login_screen.dart';
import 'widgets/screens/home_screen.dart';

void main() => runApp(const MyApp());

final GoRouter _router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => LoginScreen(),
      routes: [
        GoRoute(
          path: 'home',
          builder: (context, state) {
            final data = state.extra as Map<String, String>;
            return HomeScreen(
              username: data['username']!,
              email: data['email']!,
            );
          },
        ),
      ],
    ),
  ],
);

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      routerConfig: _router,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true),
    );
  }
}
