import 'package:flutter/material.dart';
import '../../constants/app_theme.dart';
import '../../services/auth_service.dart';
import '../../widgets/shared_widgets.dart';
import '../../widgets/custom_input.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _idController = TextEditingController();
  final _passController = TextEditingController();
  bool _isLoading = false;

  void _handleLogin() async {
    setState(() => _isLoading = true);

    final id = _idController.text.trim();
    final password = _passController.text.trim();

    final success = await AuthService().login(id, password);

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (success) {
      final role = AuthService().currentUser['role'];

      // --- ENFORCE ROLE-SPECIFIC NAVIGATION ---
      if (role == 'admin') {
        Navigator.pushReplacementNamed(context, '/admin');
      } else if (role == 'cashier') {
        Navigator.pushReplacementNamed(context, '/cashier');
      } else if (role == 'student') {
        Navigator.pushReplacementNamed(context, '/student');
      } else {
        Navigator.pushReplacementNamed(context, '/home');
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Login Failed. Check credentials.')),
      );
    }
  }

  // --- PANEL REQUIREMENT: Forgot Password ---
  void _showForgotPasswordDialog() {
    final emailController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Reset Password"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Enter your Student ID or Email to receive a password reset link."),
            const SizedBox(height: 15),
            TextField(
              controller: emailController,
              decoration: const InputDecoration(
                labelText: "Student ID / Email",
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // Simulation of email sending
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Reset link sent to your registered email address."),
                  backgroundColor: AppTheme.success,
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.lpuRed, foregroundColor: Colors.white),
            child: const Text("Send Reset Link"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const RedBackgroundShape(),
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Card(
                elevation: 10,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                surfaceTintColor: Colors.white,
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 40),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Welcome\nLPU!', textAlign: TextAlign.center, style: TextStyle(color: AppTheme.lpuRed, fontSize: 32, fontWeight: FontWeight.w800, height: 1.2)),
                      const SizedBox(height: 30),
                      CustomInput(controller: _idController, hint: 'Student Number / Staff ID', icon: Icons.badge_outlined, keyboardType: TextInputType.text),
                      const SizedBox(height: 15),
                      CustomInput(controller: _passController, hint: 'Password', icon: Icons.lock_outline, isPassword: true),

                      // --- PANEL REQUIREMENT: VISIBLE FORGOT PASSWORD LINK ---
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: _showForgotPasswordDialog,
                          child: const Text(
                            "Forgot Password?",
                            style: TextStyle(color: AppTheme.textMuted, fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),

                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _handleLogin,
                          style: ElevatedButton.styleFrom(backgroundColor: AppTheme.lpuRed, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)), elevation: 5),
                          child: Text(_isLoading ? 'Authenticating...' : 'Login', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}