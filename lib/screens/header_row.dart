import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloudinary_public/cloudinary_public.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../controllers/guest_controller.dart';
class HeaderRow extends StatelessWidget {
  final GuestController guestCtrl;
  final bool showHello;
  final bool showEmail;
  final double avatarRadius;

  const HeaderRow({
    super.key,
    required this.guestCtrl,
    this.showHello = true,
    this.showEmail = false,
    this.avatarRadius = 25,
  });

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final email = user?.email ?? '';

    return Obx(() {
      final username =
      guestCtrl.username.value.isNotEmpty ? guestCtrl.username.value : "Guest";

      return Row(
        children: [
          GestureDetector(
            onTap: () async {
              await _pickAndUploadProfileImage();
              Get.snackbar(
                "Profile Updated",
                "Your profile picture has been updated",
                snackPosition: SnackPosition.TOP,
                backgroundColor: Colors.black87,
                colorText: Colors.white,
              );
            },
            child: CircleAvatar(
              radius: avatarRadius,
              backgroundColor: Colors.white24,
              backgroundImage: guestCtrl.photoURL.value.isNotEmpty
                  ? NetworkImage(guestCtrl.photoURL.value)
                  : const AssetImage('assets/images/cat.png') as ImageProvider,
              child: guestCtrl.photoURL.value.isEmpty
                  ? const Icon(Icons.person, color: Colors.white)
                  : null,
            ),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                showHello ? "Hello, $username" : username,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (showEmail && email.isNotEmpty)
                Text(
                  email,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
            ],
          ),
        ],
      );
    });
  }

  Future<void> _pickAndUploadProfileImage() async {
    final picker = ImagePicker();
    final cloudinary = CloudinaryPublic('dre1hcks8', 'flutter_upload', cache: false);

    final file = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 25,
    );
    if (file == null) return;

    try {
      final response = await cloudinary.uploadFile(
        CloudinaryFile.fromFile(file.path, resourceType: CloudinaryResourceType.Image),
      );

      guestCtrl.photoURL.value = response.secureUrl;
      await guestCtrl.saveToFirestore();
    } catch (e) {
      Get.snackbar(
        'Upload failed',
        e.toString(),
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red,
      );
    }
  }
}
