import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'auth_service.dart';
import 'forgetpw.dart';
import 'login_page.dart';
import 'bottomnavigation/navigations.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final AuthService _authService = AuthService();
  final Color mainColor = const Color(0xFF1460A2);

  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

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
                BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 4)),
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

  Future<void> _register() async {
    if (_usernameController.text.isEmpty ||
        _emailController.text.isEmpty ||
        _passwordController.text.isEmpty) {
      _showTopMessage("Please fill all fields", success: false);
      return;
    }

    setState(() => _loading = true);

    try {
      final userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      // Update display name
      await userCredential.user?.updateDisplayName(_usernameController.text.trim());

      // Automatically assign role
      String defaultRole = "guest"; // Change to "user" if needed

      // Save user data in Firestore
      await FirebaseFirestore.instance.collection("users").doc(userCredential.user!.uid).set({
        "username": _usernameController.text.trim(),
        "email": _emailController.text.trim(),
        "role": defaultRole,
        "createdAt": FieldValue.serverTimestamp(),
      });

      _showTopMessage("Account created! Please log in.");

      await Future.delayed(const Duration(milliseconds: 800));
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
    } on FirebaseAuthException catch (e) {
      String msg = "Registration failed";
      if (e.code == 'email-already-in-use') msg = "This email is already registered";
      else if (e.code == 'weak-password') msg = "Password must be at least 6 characters";
      else if (e.code == 'invalid-email') msg = "Invalid email address";

      _showTopMessage(msg, success: false);
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _googleSignIn() async {
    try {
      await _authService.signInWithGoogle();
      if (!mounted) return;

      await FirebaseAuth.instance.signOut();
      _showTopMessage("Google account linked. Please log in.");

      await Future.delayed(const Duration(milliseconds: 800));
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
    } catch (_) {
      _showTopMessage("Google sign-in failed", success: false);
    }
  }

  Future<void> _guestLogin() async {
    try {
      await _authService.signInAsGuest();
      if (!mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => Navigations()));
    } catch (_) {
      _showTopMessage("Guest login failed", success: false);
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
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Align(
                  alignment: Alignment.topRight,
                  child: TextButton(
                    onPressed: _guestLogin,
                    child: const Text("Skip", style: TextStyle(color: Colors.white)),
                  ),
                ),
                const SizedBox(height: 20),
                Container(
                  width: 70,
                  height: 4,
                  decoration: BoxDecoration(color: mainColor, borderRadius: BorderRadius.circular(10)),
                ),
                const SizedBox(height: 24),
                const Text(
                  "Create\nYour Account",
                  style: TextStyle(fontSize: 38, height: 1.1, fontWeight: FontWeight.w800, color: Colors.white),
                ),
                const SizedBox(height: 12),
                const Text("One step away from getting started.", style: TextStyle(fontSize: 16, color: Colors.white60)),
                const SizedBox(height: 40),
                _inputField("Username", _usernameController),
                const SizedBox(height: 16),
                _inputField("Email", _emailController),
                const SizedBox(height: 16),
                _inputField("Password", _passwordController, obscure: true),
                const SizedBox(height: 22),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const ForgotPasswordPage()));
                    },
                    child: const Text("Forgot Password?", style: TextStyle(color: Colors.white)),
                  ),
                ),
                const SizedBox(height: 22),
                _primaryButton(text: _loading ? "Creating..." : "Sign Up", onTap: _loading ? null : _register),
                const SizedBox(height: 14),
                _googleButton(),
                const SizedBox(height: 20),
                Center(
                  child: GestureDetector(
                    onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen())),
                    child: const Text("Already have an account? Sign in", style: TextStyle(color: Colors.white70)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _inputField(String hint, TextEditingController controller, {bool obscure = false}) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white38),
        filled: true,
        fillColor: Colors.black26,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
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
          child: Center(child: Text(text, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
        ),
      ),
    );
  }

  Widget _googleButton() {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: OutlinedButton(
        onPressed: _googleSignIn,
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: Colors.white24),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset('assets/images/google.png', height: 28),
            const SizedBox(width: 10),
            const Text("Continue with Google", style: TextStyle(color: Colors.white70)),
          ],
        ),
      ),
    );
  }
}
