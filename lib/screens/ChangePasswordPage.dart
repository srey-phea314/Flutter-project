import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({super.key});

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final Color mainColor = const Color(0xFF1460A2);
  final TextEditingController oldPasswordController = TextEditingController();
  final TextEditingController newPasswordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();

  bool showOldPassword = false;
  bool showNewPassword = false;
  bool showConfirmPassword = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: mainColor.withOpacity(0.95),
      appBar: AppBar(
        title: const Text(
          "Change Password", style: TextStyle(color: Colors.white),),
        centerTitle: true,
        backgroundColor: mainColor,
        elevation: 2,
        iconTheme: IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 30),
            _buildPasswordField(
              controller: oldPasswordController,
              label: "Old Password",
              showPassword: showOldPassword,
              onToggle: () =>
                  setState(() => showOldPassword = !showOldPassword),
            ),
            const SizedBox(height: 16),
            _buildPasswordField(
              controller: newPasswordController,
              label: "New Password",
              showPassword: showNewPassword,
              onToggle: () =>
                  setState(() => showNewPassword = !showNewPassword),
            ),
            const SizedBox(height: 16),
            _buildPasswordField(
              controller: confirmPasswordController,
              label: "Confirm Password",
              showPassword: showConfirmPassword,
              onToggle: () =>
                  setState(() => showConfirmPassword = !showConfirmPassword),
            ),
            const SizedBox(height: 30),

            // Save Button
            ElevatedButton(
              onPressed: _savePassword,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20)),
                backgroundColor: Colors.amber.shade400,
                elevation: 4,
              ),
              child: const Text(
                "Save Password",
                style: TextStyle(fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              "Your password should be at least 6 characters long.",
              style: TextStyle(color: Colors.white70, fontSize: 14),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPasswordField({
    required TextEditingController controller,
    required String label,
    required bool showPassword,
    required VoidCallback onToggle,
  }) {
    return TextField(
      controller: controller,
      obscureText: !showPassword,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.white70),
        filled: true,
        fillColor: Colors.white24,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        prefixIcon: const Icon(Icons.lock, color: Colors.white70),
        suffixIcon: IconButton(
          icon: Icon(showPassword ? Icons.visibility : Icons.visibility_off,
              color: Colors.white70),
          onPressed: onToggle,
        ),
      ),
      style: const TextStyle(color: Colors.white),
    );
  }

  void _savePassword() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      Get.snackbar("Error", "No user logged in",
          backgroundColor: Colors.white70, colorText: mainColor);
      return;
    }

    String oldPw = oldPasswordController.text.trim();
    String newPw = newPasswordController.text.trim();
    String confirmPw = confirmPasswordController.text.trim();

    if (oldPw.isEmpty || newPw.isEmpty || confirmPw.isEmpty) {
      Get.snackbar("Error", "Please fill in all fields",
          backgroundColor: Colors.white70,
          colorText: mainColor,
          snackPosition: SnackPosition.BOTTOM);
      return;
    }

    if (newPw != confirmPw) {
      Get.snackbar("Error", "New passwords do not match",
          backgroundColor: Colors.white70,
          colorText: mainColor,
          snackPosition: SnackPosition.BOTTOM);
      return;
    }

    if (newPw.length < 8) {
      Get.snackbar("Error", "Password must be at least 8 characters",
          backgroundColor: Colors.white70,
          colorText: mainColor,
          snackPosition: SnackPosition.BOTTOM);
      return;
    }

    try {
      // Reauthenticate the user with old password
      final cred = EmailAuthProvider.credential(
          email: user.email!, password: oldPw);
      await user.reauthenticateWithCredential(cred);

      // Update password
      await user.updatePassword(newPw);

      Get.snackbar("Success", "Password changed successfully!",
          backgroundColor: Colors.white70,
          colorText: mainColor,
          snackPosition: SnackPosition.BOTTOM);

      oldPasswordController.clear();
      newPasswordController.clear();
      confirmPasswordController.clear();
    } on FirebaseAuthException catch (e) {
      if (e.code == 'wrong-password') {
        Get.snackbar("Error", "Old password is incorrect",
            backgroundColor: Colors.white70,
            colorText: mainColor,
            snackPosition: SnackPosition.BOTTOM);
      } else {
        Get.snackbar("Error", e.message ?? "Something went wrong",
            backgroundColor: Colors.white70,
            colorText: mainColor,
            snackPosition: SnackPosition.BOTTOM);
      }
    }
  }
}