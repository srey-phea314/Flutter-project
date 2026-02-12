import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:project2/screens/Home.dart';
import '../controllers/guest_controller.dart';
import '../bottomnavigation/navigations.dart';
import 'checkout_page.dart';

class CartPage extends StatelessWidget {
  CartPage({super.key});

  final GuestController guestCtrl = Get.find<GuestController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1460A2),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1460A2),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () {
            // Navigate to Navigations page on back press
            Get.offAll(() => Navigations());
          },
        ),
        title: const Text(
          "Your Cart",
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: Obx(() {
        if (guestCtrl.cartItems.isEmpty) {
          return const Center(
            child: Text(
              "Your cart is empty",
              style: TextStyle(color: Colors.white, fontSize: 18),
            ),
          );
        }

        return ListView(
          padding: const EdgeInsets.all(12),
          children: [
            ...guestCtrl.cartItems.map((item) => _cartItemCard(item)).toList(),
            const SizedBox(height: 12),
            // Add more items button
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () {
                  Get.offAll(() => Navigations());
                },
                icon: const Icon(Icons.add, color: Colors.white),
                label: const Text(
                  "Add more items",
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ),
            const SizedBox(height: 12),
            _summaryBox(),
          ],
        );
      }),
    );
  }

  Widget _cartItemCard(dynamic item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF1C6CB5),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: CachedNetworkImage(
              imageUrl: item.imageUrl,
              width: 80,
              height: 80,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                Text(
                  "\$${item.price.toStringAsFixed(2)}",
                  style: const TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Obx(() {
                      final isFav = guestCtrl.favoriteDrinks.contains(item.title);
                      return GestureDetector(
                        onTap: () => guestCtrl.toggleFavorite(item.title),
                        child: Icon(
                          isFav ? Icons.favorite : Icons.favorite_border,
                          size: 18,
                          color: Colors.redAccent,
                        ),
                      );
                    }),
                    const SizedBox(width: 6),
                    const Text(
                      "Favorite",
                      style: TextStyle(color: Colors.white70),
                    ),
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 12),
                      height: 18,
                      width: 1,
                      color: Colors.white38,
                    ),
                    GestureDetector(
                      onTap: () => guestCtrl.removeFromCart(item.title),
                      child: const Icon(Icons.delete,
                          size: 18, color: Colors.white70),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Column(
            children: [
              IconButton(
                icon: const Icon(Icons.add, color: Colors.white),
                onPressed: () => guestCtrl.increaseQty(item.title),
              ),
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  item.quantity.toString(),
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.remove, color: Colors.white),
                onPressed: () => guestCtrl.decreaseQty(item.title),
              ),
            ],
          ),
        ],
      ),
    );
  }
  Widget _summaryBox() {
    double subtotal =
    guestCtrl.cartItems.fold(0, (sum, item) => sum + (item.price * item.quantity));
    double delivery = 0.50;
    double service = 0.05;
    double vat = subtotal * 0.06;
    double total = subtotal + delivery + service + vat;

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white30,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            children: [
              _row("Subtotal", subtotal),
              _row("Standard delivery", delivery),
              _row("Service fee", service),
              _row("VAT", vat),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Total (incl. fees and tax)",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    "\$${total.toStringAsFixed(2)}",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.red,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Divider(
                thickness: 1,
                color: Colors.black26,
              ),
              const SizedBox(height: 8),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFB54A10),
                  minimumSize: const Size(double.infinity, 48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                onPressed: () {
                  Get.to(() => CheckoutPage(isGuest: guestCtrl.isGuest.value));
                },

                child: const Text(
                  "Review payment and address",
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _row(String title, double value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(color: Colors.white70)),
          Text(
            "\$${value.toStringAsFixed(2)}",
            style: const TextStyle(color: Colors.white),
          ),
        ],
      ),
    );
  }
}
