import 'package:flutter/material.dart';
import '../../constants/app_theme.dart';
import '../../services/auth_service.dart';
import '../../widgets/custom_input.dart';

// --- ADMIN CONTROLLED STUDENT REGISTRATION ---
class AdminCreateStudentScreen extends StatefulWidget {
  const AdminCreateStudentScreen({super.key});
  @override
  State<AdminCreateStudentScreen> createState() => _AdminCreateStudentScreenState();
}

class _AdminCreateStudentScreenState extends State<AdminCreateStudentScreen> {
  final _idController = TextEditingController();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passController = TextEditingController();
  bool _isLoading = false;

  void _handleCreateStudent() async {
    if (!mounted) return;

    final id = _idController.text.trim();
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final pass = _passController.text.trim();

    if (id.isEmpty || name.isEmpty || email.isEmpty || pass.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('All fields are required to create an account.')));
      return;
    }

    if (AuthService().getRole(id) != 'student') {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('ID validation failed. Student ID must not match Staff/Admin prefix.')));
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Perform Async Registration (Saves to Firestore)
      await AuthService().register(id, name, email, pass);

      if (!mounted) return;

      // Clear fields upon success
      _idController.clear();
      _nameController.clear();
      _emailController.clear();
      _passController.clear();

      // --- NEW: Enhanced Feedback for Panel (Email Notification) ---
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Success: Student $name created. Activation email sent to $email.'),
        backgroundColor: AppTheme.success,
        duration: const Duration(seconds: 4),
      ));

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Error creating account: ${e.toString()}'),
        backgroundColor: AppTheme.danger,
      ));
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Registrar / Admin Panel', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: AppTheme.lpuRed,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(30),
          child: Card(
            elevation: 4,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 40),
              child: SizedBox(
                width: 400,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('Student Registration', textAlign: TextAlign.center, style: TextStyle(color: AppTheme.textMain, fontSize: 24, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 8),
                    const Text('Create account and send activation link.', textAlign: TextAlign.center, style: TextStyle(color: AppTheme.textMuted, fontSize: 12)),
                    const SizedBox(height: 20),
                    CustomInput(controller: _idController, hint: 'Student Number', keyboardType: TextInputType.text),
                    const SizedBox(height: 15),
                    CustomInput(controller: _nameController, hint: 'Full Name'),
                    const SizedBox(height: 15),
                    CustomInput(controller: _emailController, hint: 'LPU Email Address', keyboardType: TextInputType.emailAddress),
                    const SizedBox(height: 15),
                    CustomInput(controller: _passController, hint: 'Initial Password', isPassword: true),
                    const SizedBox(height: 30),
                    ElevatedButton(
                      onPressed: _isLoading ? null : _handleCreateStudent,
                      style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.lpuRed,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          elevation: 5
                      ),
                      child: Text(_isLoading ? 'Processing...' : 'CREATE ACCOUNT & SEND EMAIL', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}