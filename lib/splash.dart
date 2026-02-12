import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'introscreen/OnboardingScreen.dart';
import 'bottomnavigation/navigations.dart';
import 'admin_home.dart';
import 'admin/viewproduct.dart';
import 'controllers/guest_controller.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  final String appName = "CoffeeZio";

  // Letter animations
  late List<AnimationController> _letterControllers;
  late List<Animation<Offset>> _letterSlideAnimations;
  late List<Animation<double>> _letterRotateAnimations;
  late List<Animation<double>> _letterScaleAnimations;

  // GIF animation
  bool showGif = false;
  late AnimationController _gifController;
  late Animation<double> _gifScale;
  late Animation<double> _gifFade;

  @override
  void initState() {
    super.initState();

    _initAnimations();
    _startAnimations();
    _navigateAfterSplash();
  }

  void _initAnimations() {
    _letterControllers = List.generate(appName.length, (index) {
      return AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 800),
      );
    });

    _letterSlideAnimations = List.generate(appName.length, (index) {
      final startOffset = Offset(
        (index % 2 == 0 ? -2.5 : 2.5) * (1 - index / appName.length),
        (index.isEven ? -1.5 : 1.5) * (0.5 + index / appName.length),
      );
      return Tween<Offset>(begin: startOffset, end: Offset.zero).animate(
        CurvedAnimation(parent: _letterControllers[index], curve: Curves.easeOutBack),
      );
    });

    _letterRotateAnimations = List.generate(appName.length, (index) {
      final startAngle = (index % 2 == 0 ? -0.7 : 0.7);
      return Tween<double>(begin: startAngle, end: 0.0).animate(
        CurvedAnimation(parent: _letterControllers[index], curve: Curves.easeOutBack),
      );
    });

    _letterScaleAnimations = List.generate(appName.length, (index) {
      return Tween<double>(begin: 0.3, end: 1.0).animate(
        CurvedAnimation(parent: _letterControllers[index], curve: Curves.elasticOut),
      );
    });

    _gifController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    );

    _gifScale = Tween<double>(begin: 0.95, end: 1.08).animate(
      CurvedAnimation(parent: _gifController, curve: Curves.easeInOut),
    );

    _gifFade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _gifController, curve: Curves.easeIn),
    );
  }

  void _startAnimations() {
    for (int i = 0; i < _letterControllers.length; i++) {
      Future.delayed(Duration(milliseconds: 150 * i), () {
        _letterControllers[i].forward();
      });
    }

    Future.delayed(Duration(milliseconds: 150 * appName.length + 500), () {
      setState(() {
        showGif = true;
        _gifController.repeat(reverse: true);
      });
    });
  }

  Future<void> _navigateAfterSplash() async {
    await Future.delayed(const Duration(seconds: 4));

    User? user = FirebaseAuth.instance.currentUser;
    final guestCtrl = Get.find<GuestController>();

    if (user != null) {
      // Logged-in user
      final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      final role = doc.data()?['role'] ?? 'user';

      if (!mounted) return;
      if (role == 'admin') {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const AdminHomePage()));
      } else {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => Navigations()));
      }
    } else if (guestCtrl.guestId.isNotEmpty) {
      // Guest user
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => Navigations()));
    } else {
      // First-time user
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => OnboardingScreen()));
    }
  }

  @override
  void dispose() {
    for (var c in _letterControllers) c.dispose();
    _gifController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1460A2),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Letters
            Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(appName.length, (index) {
                return AnimatedBuilder(
                  animation: _letterControllers[index],
                  builder: (context, child) {
                    return Transform.translate(
                      offset: _letterSlideAnimations[index].value * 100,
                      child: Transform.rotate(
                        angle: _letterRotateAnimations[index].value,
                        child: Transform.scale(
                          scale: _letterScaleAnimations[index].value,
                          child: ShaderMask(
                            shaderCallback: (rect) {
                              return LinearGradient(
                                colors: [Colors.orange.shade200, Colors.red.shade200],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ).createShader(rect);
                            },
                            child: Text(
                              appName[index],
                              style: TextStyle(
                                fontSize: 52,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                shadows: [
                                  Shadow(
                                    blurRadius: 10,
                                    color: Colors.black.withOpacity(0.5),
                                    offset: const Offset(3, 3),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
              }),
            ),

            const SizedBox(height: 50),

            if (showGif)
              FadeTransition(
                opacity: _gifFade,
                child: ScaleTransition(
                  scale: _gifScale,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.brown.shade200.withOpacity(0.25),
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.brown.shade900.withOpacity(0.5),
                          blurRadius: 12,
                          spreadRadius: 1,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(25),
                    child: Image.asset(
                      'assets/gif/bear.gif',
                      width: 220,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
