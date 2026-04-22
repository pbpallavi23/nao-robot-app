import 'package:flutter/material.dart';
import 'package:nao/screens/log_in.dart';
import 'package:nao/screens/sign_up.dart';
import 'package:nao/screens/sleep.dart';
import 'package:nao/screens/settings.dart';
import 'package:nao/screens/edit_profile.dart';
import 'package:nao/screens/connected.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'My App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0F4C7D)),
      ),
      home: const AuthWrapper(), // Default home page
      routes: {
        '/login': (context) => const LogIn(),
        '/signup': (context) => const SignUp(),
        '/sleep': (context) => const Sleep(),
        '/settings': (context) => const Settings(),
        '/edit_profile': (context) => const EditProfile(),
        '/connected': (context) => const Connected(),
      },
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    bool isLoggedIn = DateTime.now().millisecond % 2 == 0;

    if (isLoggedIn) {
      return const Sleep();
    } else {
      return const LogIn();
    }
  }
}
