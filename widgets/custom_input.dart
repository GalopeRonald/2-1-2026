import 'package:flutter/material.dart';

// Recreates the custom input fields
class CustomInput extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final bool isPassword;
  final TextInputType keyboardType;
  final IconData? icon;

  const CustomInput({super.key, required this.controller, required this.hint, this.isPassword = false, this.keyboardType = TextInputType.text, this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF9F9F9),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: TextField(
        controller: controller,
        obscureText: isPassword,
        // FIX: Disable suggestions and autocorrect for password fields
        // This resolves issues where backspace/delete might be blocked by keyboard logic
        enableSuggestions: !isPassword,
        autocorrect: !isPassword,
        // Use visiblePassword type if it's a password field to ensure standard keyboard behavior
        keyboardType: isPassword ? TextInputType.visiblePassword : keyboardType,
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon: icon != null ? Icon(icon, color: Colors.grey, size: 20) : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          hintStyle: const TextStyle(fontSize: 14, color: Colors.grey),
        ),
      ),
    );
  }
}