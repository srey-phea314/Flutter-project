import 'package:flutter/material.dart';
import 'package:get/get.dart';

class OrderSuccessPage extends StatelessWidget {
  final double subtotal;
  final double deliveryFee;
  final double total;
  final String paymentMethod;
  final String address;
  final String orderId;

  const OrderSuccessPage({
    super.key,
    required this.subtotal,
    required this.deliveryFee,
    required this.total,
    required this.paymentMethod,
    required this.address,
    required this.orderId,
  });

  void _goHome() {
    Get.offAllNamed('/home');
  }

  void _showSuccessDialog() {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Success!"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.check_circle, size: 50, color: Color(0xFF8E2DE2)),
            SizedBox(height: 12),
            Text("Your order has been placed successfully ☕"),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Get.back();
              _goHome();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF8E2DE2),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text(
              "Go to Home",
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
      barrierDismissible: false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final double topPadding = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      body: Stack(
        children: [
          // Header gradient
          Container(
            height: 300 + topPadding,
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF8E2DE2), Color(0xFF4A00E0)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(50),
                bottomRight: Radius.circular(50),
              ),
            ),
          ),
          // SafeArea content
          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 40),
                // Celebration icon and text
                const Icon(Icons.emoji_events_rounded, size: 80, color: Colors.white),
                const SizedBox(height: 10),
                const Text(
                  "Order Confirmed!",
                  style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white),
                ),
                const SizedBox(height: 6),
                const Text(
                  "Your coffee is on its way ☕",
                  style: TextStyle(fontSize: 16, color: Colors.white70),
                ),
                const SizedBox(height: 40),
                // Expanded list with cards
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 0),
                    children: [
                      _floatingCard(), // Floating card overlapping header
                      const SizedBox(height: 20),
                      _orderSummaryCard(),
                      const SizedBox(height: 20),
                      _statusTracker(),
                      const SizedBox(height: 20),
                      _deliveryCard(),
                      const SizedBox(height: 20),
                      _paymentCard(),
                      const SizedBox(height: 30),
                      _thankYouCard(),
                      const SizedBox(height: 30),
                      _confirmButton(),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  Widget _floatingCard() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
      margin: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: const BoxDecoration(
              color: Color(0xFF8E2DE2),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.check, color: Colors.white, size: 28),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text(
                "Order Confirmed",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 4),
              Text(
                "You will receive your coffee shortly",
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
            ],
          ),
        ],
      ),
    );
  }
  Widget _orderSummaryCard() {
    return _card(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Order Summary",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          const SizedBox(height: 12),
          _infoRow("Order ID", "#$orderId"),
          _infoRow("Order Time", "Just now"),
          const Divider(height: 24, color: Colors.grey),
          _priceRow("Subtotal", subtotal),
          _priceRow("Delivery Fee", deliveryFee),
          const Divider(height: 24, color: Colors.grey),
          _priceRow("Total", total, bold: true),
        ],
      ),
    );
  }

  // ================= STATUS TRACKER =================
  Widget _statusTracker() {
    return _card(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Order Status",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          const SizedBox(height: 16),
          _progressStep("Order Received", true),
          _progressStep("Preparing Coffee", true),
          _progressStep("Out for Delivery", false),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: 0.66,
              backgroundColor: Colors.grey[300],
              color: const Color(0xFF8E2DE2),
              minHeight: 6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _progressStep(String title, bool active) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          CircleAvatar(
            radius: 14,
            backgroundColor: active ? const Color(0xFF8E2DE2) : Colors.grey[300],
            child: Icon(
              active ? Icons.check : Icons.circle,
              size: 16,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            title,
            style: TextStyle(
              fontWeight: active ? FontWeight.w600 : FontWeight.normal,
              color: active ? Colors.black : Colors.grey,
            ),
          ),
        ],
      ),
    );
  }
  Widget _deliveryCard() {
    return _card(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Delivery Details",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          _infoRow("Address", address),
          _infoRow("ETA", "25 – 35 min"),
        ],
      ),
    );
  }

  // ================= PAYMENT CARD =================
  Widget _paymentCard() {
    return _card(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Payment Summary",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          _infoRow("Payment Method", paymentMethod),
        ],
      ),
    );
  }

  // ================= THANK YOU CARD =================
  Widget _thankYouCard() {
    return _card(
      Column(
        children: const [
          Icon(Icons.coffee_outlined, color: Color(0xFF8E2DE2), size: 50),
          SizedBox(height: 10),
          Text("Thank you for your order!",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          SizedBox(height: 6),
          Text("Enjoy your Drink ☕", style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }
  Widget _confirmButton() {
    return ElevatedButton(
      onPressed: _showSuccessDialog,
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF8E2DE2),
        minimumSize: const Size(double.infinity, 56),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      child: const Text(
        "Continue & Confirm",
        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white),
      ),
    );
  }
  Widget _card(Widget child) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _infoRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(child: Text(title, style: const TextStyle(color: Colors.grey))),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  Widget _priceRow(String title, double value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Text(title),
          const Spacer(),
          Text(
            "\$${value.toStringAsFixed(2)}",
            style: TextStyle(
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
              fontSize: bold ? 16 : 14,
            ),
          ),
        ],
      ),
    );
  }
}
