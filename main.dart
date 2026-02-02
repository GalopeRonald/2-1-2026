import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'constants/app_theme.dart';
import 'screens/splash_screen.dart';
import 'screens/portal/home_portal_screen.dart';
import 'screens/portal/student_view_screen.dart';
import 'screens/portal/cashier_view_screen.dart';
import 'screens/portal/admin_view_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/portal/student_payment_view_screen.dart';
import 'screens/portal/admin_create_student_screen.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    if (kIsWeb) {

      await Firebase.initializeApp(
        options: const FirebaseOptions(
          apiKey: "AIzaSyChmjWZhfDanrSMc3zO8L-Xy7_rZDqkrsc",
          appId: "1:44237232264:web:22a043c7b3b76e969e273d",
          messagingSenderId: "44237232264",
          projectId: "lpu-queue",
          authDomain: "lpu-queue.firebaseapp.com",
          storageBucket: "lpu-queue.firebasestorage.app",
        ),
      );
    } else {

      await Firebase.initializeApp();
    }
  } catch (e) {
    print("Firebase Initialization Error: $e");
  }

  runApp(const LpuQueueApp());
}

class LpuQueueApp extends StatelessWidget {
  const LpuQueueApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LPU Queue',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      home: const SplashScreen(),
      routes: {

        '/login': (context) => const LoginScreen(),
        '/home': (context) => const HomePortalScreen(),
        '/student': (context) => StudentViewScreen(),
        '/student_payment': (context) => const StudentPaymentViewScreen(),
        '/cashier': (context) => const CashierViewScreen(),
        '/admin': (context) => const AdminViewScreen(),
        '/admin_create_student': (context) => const AdminCreateStudentScreen(), // NEW ROUTE
      },
    );
  }
}