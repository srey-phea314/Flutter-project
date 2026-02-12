import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloudinary_public/cloudinary_public.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../controllers/guest_controller.dart';
import 'personolinfo.dart';
import 'order history.dart';
import '../login_page.dart';
import '../bottomnavigation/navigations.dart';
import 'ChangePasswordPage.dart';
import 'settingscreen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  final Color mainColor = const Color(0xFF1460A2);
  final guestCtrl = Get.find<GuestController>();

  late AnimationController _fadeController;
  late Animation<double> _fade;

  int orderCount = 0;
  String membershipStatus = "Regular";
  double membershipProgress = 0.0;
  int walletCoins = 0;

  @override
  void initState() {
    super.initState();
    _fadeController =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    _fade = CurvedAnimation(parent: _fadeController, curve: Curves.easeIn);
    _fadeController.forward();

    _loadUserProfile();
    _fetchOrdersAndCalculateCoins();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  // ========================= LOAD USER PROFILE =========================
  Future<void> _loadUserProfile() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final doc =
    await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
    final data = doc.data();

    guestCtrl.username.value = user.displayName ?? data?['username'] ?? 'User';
    guestCtrl.photoURL.value = data?['photoURL'] ?? '';
  }

  // ========================= FETCH ORDERS & CALCULATE COINS =========================
  Future<void> _fetchOrdersAndCalculateCoins() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final snap = await FirebaseFirestore.instance
        .collection('orders')
        .where('userId', isEqualTo: user.uid)
        .get();

    setState(() {
      orderCount = snap.docs.length;

      // Calculate coins based on orders (example: 10 coins per order)
      walletCoins = orderCount * 10;

      // Calculate membership progress
      if (orderCount >= 10) {
        membershipStatus = "VIP";
        membershipProgress = 1.0;
      } else {
        membershipStatus = "Regular";
        membershipProgress = orderCount / 10;
      }
    });
  }

  // ========================= PROFILE IMAGE =========================
  void _showPickOptionsDialog() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.photo_camera),
            title: const Text('Take Photo'),
            onTap: () {
              Navigator.pop(context);
              _pickAndUploadProfileImage(ImageSource.camera);
            },
          ),
          ListTile(
            leading: const Icon(Icons.photo_library),
            title: const Text('Choose from Gallery'),
            onTap: () {
              Navigator.pop(context);
              _pickAndUploadProfileImage(ImageSource.gallery);
            },
          ),
        ],
      ),
    );
  }

  Future<void> _pickAndUploadProfileImage(ImageSource source) async {
    final picker = ImagePicker();
    final cloudinary =
    CloudinaryPublic('dre1hcks8', 'flutter_upload', cache: false);

    final file = await picker.pickImage(source: source, imageQuality: 30);
    if (file == null) return;

    final response = await cloudinary.uploadFile(
      CloudinaryFile.fromFile(file.path, resourceType: CloudinaryResourceType.Image),
    );

    guestCtrl.photoURL.value = response.secureUrl;

    // Save to Firestore
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        'photoURL': response.secureUrl,
      }, SetOptions(merge: true));
    }
  }

  // ========================= EDIT USERNAME =========================
  void _editUsername() {
    TextEditingController controller =
    TextEditingController(text: guestCtrl.username.value ?? "");

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Edit Username"),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: "Enter new username"),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              guestCtrl.username.value = controller.text.trim();

              final user = FirebaseAuth.instance.currentUser;
              if (user != null) {
                await FirebaseFirestore.instance
                    .collection('users')
                    .doc(user.uid)
                    .set({
                  'username': guestCtrl.username.value,
                }, SetOptions(merge: true));

                await user.updateDisplayName(guestCtrl.username.value);
              }

              Navigator.pop(context);
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  // ========================= MENU BUTTON =========================
  Widget _menu(IconData icon, String title, VoidCallback onTap,
      {bool danger = false}) {
    return FadeTransition(
      opacity: _fade,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: danger ? Colors.red.shade50 : Colors.white,
            foregroundColor: danger ? Colors.red : Colors.black,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            elevation: 2,
          ),
          onPressed: onTap,
          child: Row(
            children: [
              const SizedBox(width: 16),
              Icon(icon),
              const SizedBox(width: 16),
              Text(title, style: const TextStyle(fontSize: 16)),
            ],
          ),
        ),
      ),
    );
  }

  // ========================= LOGOUT CONFIRMATION =========================
  Future<void> _logout() async {
    bool confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Confirm Logout"),
        content: const Text("Are you sure you want to log out?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text("Log Out"),
          ),
        ],
      ),
    );

    if (confirm) {
      await FirebaseAuth.instance.signOut();
      guestCtrl.resetToGuest();
      Get.offAll(() => Navigations());
    }
  }

  // ========================= PROFILE CARD =========================
  Widget _profileCard() {
    final user = FirebaseAuth.instance.currentUser;
    final email = user?.email ?? 'No email';

    return FadeTransition(
      opacity: _fade,
      child: Obx(() {
        final username = guestCtrl.username.value ?? "User";
        final photoURL = guestCtrl.photoURL.value ?? '';

        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [mainColor, mainColor.withOpacity(0.85)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 12,
                  offset: const Offset(0, 6)),
            ],
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Stack(
                    children: [
                      GestureDetector(
                        onTap: _showPickOptionsDialog,
                        child: CircleAvatar(
                          radius: 42,
                          backgroundColor: Colors.orange.shade200,
                          child: CircleAvatar(
                            radius: 38,
                            backgroundColor: Colors.white24,
                            backgroundImage: photoURL.isNotEmpty
                                ? NetworkImage(photoURL)
                                : const AssetImage('assets/images/cat.png')
                            as ImageProvider,
                            child: photoURL.isEmpty
                                ? const Icon(Icons.person, color: Colors.white)
                                : null,
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: CircleAvatar(
                          radius: 12,
                          backgroundColor: Colors.white,
                          child: const Icon(Icons.camera_alt,
                              size: 14, color: Colors.black87),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                username,
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 6),
                            GestureDetector(
                              onTap: _editUsername,
                              child: const Icon(Icons.edit,
                                  color: Colors.white70, size: 18),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          email,
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: LinearProgressIndicator(
                      value: membershipProgress,
                      backgroundColor: Colors.white24,
                      valueColor: AlwaysStoppedAnimation<Color>(
                          membershipStatus == "VIP"
                              ? Colors.amber.shade400
                              : Colors.grey.shade400),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    membershipStatus,
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(Icons.account_balance_wallet,
                      color: Colors.yellow.shade600),
                  const SizedBox(width: 6),
                  Text(
                    "$walletCoins coins",
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '$orderCount orders',
                      style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: mainColor,
      body: SafeArea(
        child: user == null
            ? Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.person_outline, size: 80, color: Colors.white),
              const SizedBox(height: 20),
              const Text(
                'Sign in required',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: () => Get.to(() => const LoginScreen()),
                child: const Text('Login'),
              ),
            ],
          ),
        )
            : SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              _profileCard(),
              const SizedBox(height: 24),
              _menu(Icons.person, 'Personal info',
                      () => Get.to(() => const PersonalInfoScreen())),
              _menu(Icons.history, 'Order history',
                      () => Get.to(() => const OrderHistoryPage())),
              _menu(Icons.card_giftcard, 'My Coupons', () {
                Get.snackbar("Coupons", "Feature coming soon!");
              }),
              _menu(Icons.key, 'Change Password', () {
                Get.to(() => const ChangePasswordPage());
              }),
              _menu(Icons.settings, 'Settings', () {
                Get.to(() => SettingsScreen());
              }),
              _menu(Icons.logout, 'Log out', _logout, danger: true),
            ],
          ),
        ),
      ),
    );
  }
}
