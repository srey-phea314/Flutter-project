import 'package:flutter/material.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // State variables for the switches
  bool isDarkMode = false;
  bool notifications = true;
  bool sound = true;

  @override
  Widget build(BuildContext context) {
    // Dynamic background color based on Dark Mode toggle
    final Color bgColor = isDarkMode ? Colors.black : const Color(0xFF1460A2);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Settings",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.shopping_bag_outlined, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Column(
          children: [
            // 1. Dark Mode Toggle
            _buildSettingItem(
              icon: Icons.nights_stay_outlined,
              title: "Dark Mode",
              subtitle: "Receive push notifications",
              trailing: Switch(
                value: isDarkMode,
                activeColor: Colors.greenAccent,
                onChanged: (value) => setState(() => isDarkMode = value),
              ),
            ),
            const SizedBox(height: 12),

            // 2. Language Selection
            _buildSettingItem(
              icon: Icons.language_outlined,
              title: "Language",
              subtitle: "Change language",
              trailing: const Icon(Icons.chevron_right, color: Colors.white),
              onTap: () {
                // Navigate to language selection
              },
            ),
            const SizedBox(height: 12),

            // 3. Notifications Toggle
            _buildSettingItem(
              icon: Icons.notifications_none_outlined,
              title: "Notifications",
              subtitle: "Receive push notifications",
              trailing: Switch(
                value: notifications,
                activeColor: Colors.greenAccent,
                onChanged: (value) => setState(() => notifications = value),
              ),
            ),
            const SizedBox(height: 12),

            // 4. Sound Toggle
            _buildSettingItem(
              icon: Icons.volume_up_outlined,
              title: "Sound",
              subtitle: "Disable system sounds",
              trailing: Switch(
                value: sound,
                activeColor: Colors.greenAccent,
                onChanged: (value) => setState(() => sound = value),
              ),
            ),
            const SizedBox(height: 12),

          ],
        ),
      ),
      // Matching the custom Bottom Navigation Bar from your image
    );
  }

  // Reusable widget for setting rows
  Widget _buildSettingItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required Widget trailing,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05), // Subtle transparent background
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withOpacity(0.1)),
        ),
        child: Row(
          children: [
            // Icon Container
            Container(
              height: 45,
              width: 45,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white24),
              ),
              child: Icon(icon, color: Colors.white, size: 22),
            ),
            const SizedBox(width: 15),
            // Text Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: Colors.white54,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            trailing,
          ],
        ),
      ),
    );
  }
}