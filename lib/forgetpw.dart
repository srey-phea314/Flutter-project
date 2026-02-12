import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final TextEditingController _emailController = TextEditingController();
  bool _loading = false;
  OverlayEntry? _activeOverlay;

  void _showTopMessage(String message, {bool success = true}) {
    _activeOverlay?.remove();
    final overlay = Overlay.of(context);
    _activeOverlay = OverlayEntry(
      builder: (_) => Positioned(
        top: 40,
        left: 20,
        right: 20,
        child: Material(
          color: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: success ? Colors.green : Colors.red,
              borderRadius: BorderRadius.circular(14),
              boxShadow: const [
                BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 4))
              ],
            ),
            child: Row(
              children: [
                Icon(success ? Icons.check_circle : Icons.error_outline, color: Colors.white),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    message,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    overlay.insert(_activeOverlay!);
    Future.delayed(const Duration(seconds: 3), () {
      _activeOverlay?.remove();
      _activeOverlay = null;
    });
  }

  Future<void> _resetPassword() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      _showTopMessage("Please enter your email", success: false);
      return;
    }

    setState(() => _loading = true);

    try {
      // ActionCodeSettings ensures the link works in-app & on web
      final actionCodeSettings = ActionCodeSettings(
        url: 'https://project2-d6ecb.web.app', // must be in authorized domains
        handleCodeInApp: true,
        androidPackageName: 'com.example.project2', // replace with your app ID if using Android
        iOSBundleId: 'com.example.project2',       // replace with your iOS bundle ID
        dynamicLinkDomain: 'project2.page.link',   // optional for dynamic links
      );

      await FirebaseAuth.instance.sendPasswordResetEmail(
        email: email,
        actionCodeSettings: actionCodeSettings,
      );

      // Debug: fetch the last oobCode link (works only on web/admin console)
      print('[DEBUG] Password reset email sent to: $email');

      _showTopMessage("Reset link sent! Check your email.");

    } on FirebaseAuthException catch (e) {
      String msg = "Failed to send reset link";
      if (e.code == 'user-not-found') msg = "No account found with this email";
      else if (e.code == 'invalid-email') msg = "Invalid email address";

      _showTopMessage(msg, success: false);
      print('[DEBUG] FirebaseAuthException: ${e.code} - ${e.message}');
    } catch (e) {
      _showTopMessage("Unexpected error occurred", success: false);
      print('[DEBUG] Unexpected error: $e');
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0B132B), Color(0xFF1460A2), Color(0xFF0B132B)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Back + Title
                Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                    ),
                    const SizedBox(width: 25),
                    const Text(
                      "Forgot Password",
                      style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const Text(
                  "Enter your email to receive a password reset link.",
                  style: TextStyle(color: Colors.white70, fontSize: 16),
                ),
                const SizedBox(height: 40),

                // Email Input
                _inputField("Email", _emailController),
                const SizedBox(height: 20),

                // Send Button
                _primaryButton(
                  text: _loading ? "Sending..." : "Send Reset Link",
                  onTap: _loading ? null : _resetPassword,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _inputField(String hint, TextEditingController controller) {
    return TextField(
      controller: controller,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white38),
        filled: true,
        fillColor: Colors.black26,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _primaryButton({required String text, required VoidCallback? onTap}) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          padding: EdgeInsets.zero,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        child: Ink(
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Colors.blue, Colors.indigoAccent]),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Center(
            child: Text(text,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ),
      ),
    );
  }
}
