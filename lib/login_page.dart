import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../controllers/guest_controller.dart';
import 'bottomnavigation/navigations.dart';
import 'forgetpw.dart';
import 'register.dart';
import 'auth_service.dart';
import 'admin_home.dart';
import 'admin/viewproduct.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final AuthService _authService = AuthService();
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _checkIfAlreadyLoggedIn();
  }

  void _checkIfAlreadyLoggedIn() async {
    User? user = _authService.currentUser;
    if (user != null) {
      final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      final role = doc.data()?['role'] ?? 'user';
      if (!mounted) return;
      if (role == 'admin') {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const AdminHomePage()));
      } else {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => Navigations()));
      }
    }
  }

  Future<void> _moveGuestDataToUser() async {
    try {
      final guestCtrl = Get.find<GuestController>();
      final guestId = guestCtrl.guestId;
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      final guestRef = FirebaseFirestore.instance.collection('guests').doc(guestId);
      final userRef = FirebaseFirestore.instance.collection('users').doc(user.uid);

      final guestSnap = await guestRef.get();
      if (guestSnap.exists) {
        await userRef.set(guestSnap.data()!, SetOptions(merge: true));
        await guestRef.delete();
      }

      await guestCtrl.updateUserFromFirestore(user.uid);
    } catch (e) {
      print("No guest data to migrate: $e");
    }
  }

  void _login() async {
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      _showError("Please fill in all fields");
      return;
    }

    setState(() => _loading = true);
    try {
      await _authService.loginWithEmail(_emailController.text.trim(), _passwordController.text.trim());
      await _moveGuestDataToUser();

      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;
      final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      final role = doc.data()?['role'] ?? 'user';

      if (!mounted) return;
      if (role == 'admin') {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const AdminHomePage()));
      } else {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => Navigations()));
      }
    } catch (e) {
      _showError("Login failed: $e");
    } finally {
      setState(() => _loading = false);
    }
  }

  void _googleLogin() async {
    setState(() => _loading = true);
    try {
      await _authService.signInWithGoogle();
      await _moveGuestDataToUser();

      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;
      final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      final role = doc.data()?['role'] ?? 'user';

      if (!mounted) return;
      if (role == 'admin') {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const AdminViewProductsPage()));
      } else {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => Navigations()));
      }
    } catch (e) {
      _showError("Google Sign-In Error: $e");
    } finally {
      setState(() => _loading = false);
    }
  }

  void _guestLogin() async {
    try {
      await _authService.signInAsGuest();
      if (!mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => Navigations()));
    } catch (e) {
      _showError("Guest login failed: $e");
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0E3A7A),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Bear GIF as mascot
                Container(
                  height: 130,
                  width: 130,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(65),
                    border: Border.all(color: Colors.white30, width: 2),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(65),
                    child: Image.network(
                      'https://media.giphy.com/media/JIX9t2j0ZTN9S/giphy.gif',
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(height: 25),

                // Title
                const Text(
                  "Welcome Back",
                  style: TextStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                const Text(
                  "Sign in to continue",
                  style: TextStyle(color: Colors.white70, fontSize: 16),
                ),
                const SizedBox(height: 30),

                // Email & Password
                _inputField("Email", Icons.email_outlined, _emailController),
                const SizedBox(height: 16),
                _inputField("Password", Icons.lock_outline, _passwordController, obscure: true),
                const SizedBox(height: 12),

                // Forgot password
                Align(
                  alignment: Alignment.centerRight,
                  child: GestureDetector(
                    onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const ForgotPasswordPage()));
                    },
                    child: const Text("Forgot Password?", style: TextStyle(color: Colors.white70)),
                  ),
                ),
                const SizedBox(height: 25),

                // Sign In Button
                _button(_loading ? "Signing in..." : "Sign In", Colors.blueAccent, _loading ? null : _login),
                const SizedBox(height: 15),

                // Google Button
                _googleButton(),
                const SizedBox(height: 20),
                // Sign Up
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text("Don't have an account?", style: TextStyle(color: Colors.white70)),
                    GestureDetector(
                      onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const RegisterPage())),
                      child: const Text(" Sign Up", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _inputField(String hint, IconData icon, TextEditingController ctrl, {bool obscure = false}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: Colors.white38, width: 1.2),
      ),
      child: TextField(
        controller: ctrl,
        obscureText: obscure,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.white60),
          border: InputBorder.none,
          suffixIcon: Icon(icon, color: Colors.white60),
        ),
      ),
    );
  }

  Widget _button(String text, Color color, VoidCallback? onPressed) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          padding: const EdgeInsets.symmetric(vertical: 18),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        ),
        child: Text(text, style: const TextStyle(fontSize: 18, color: Colors.white)),
      ),
    );
  }

  Widget _googleButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _loading ? null : _googleLogin,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ClipOval(child: Image.asset('assets/images/google.png', height: 28, width: 28)),
            const SizedBox(width: 10),
            const Text("Sign In with Google", style: TextStyle(color: Colors.black87)),
          ],
        ),
      ),
    );
  }
}
