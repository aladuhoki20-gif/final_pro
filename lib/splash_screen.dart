import 'package:flutter/material.dart';

import 'app_style.dart';
import 'main_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() {
    return _SplashScreenState();
  }
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    goToMainScreen();
  }

  // Wait 2 seconds, then open the main screen
  Future<void> goToMainScreen() async {
    await Future.delayed(const Duration(seconds: 2));

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => const MainScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: inkColor,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.menu_book, size: 80, color: paperColor),
            const SizedBox(height: 16),
            const Text(
              'Defteri Min',
              style: TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: paperColor,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Your shop notebook',
              style: TextStyle(fontSize: 16, color: softColor),
            ),
          ],
        ),
      ),
    );
  }
}