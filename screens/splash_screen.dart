import 'package:flutter/material.dart';
import 'dart:async';
import '../constants/app_theme.dart'; // Correct relative path
import 'auth/login_screen.dart'; // Correct relative path

// --- SPLASH SCREEN ---
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Timer(const Duration(seconds: 2), () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const LoginScreen()),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lpuRed,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo Implementation
            Container(
              width: 90, // Set the desired size for the logo
              height: 90,
              padding: const EdgeInsets.all(10), // Reduced padding to fit the new image
              decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
              child: Image.asset(
                'assets/images/download.png', // Uses the new logo asset
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(height: 20),
            const Text('LPU Queue System', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 40),
            const CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Colors.white)),
          ],
        ),
      ),
    );
  }
}