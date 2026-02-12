import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:project2/screens/QRPaymentConfirmationPage.dart';

import '../controllers/guest_controller.dart';
import '../controllers/delivery_location_controller.dart';
import 'delivery_map.dart';
import 'CreditCardScreen.dart';
import 'payment_method.dart';
import 'qr-payment-option.dart';

class CheckoutPage extends StatefulWidget {
  final bool isGuest;
  const CheckoutPage({super.key, required this.isGuest});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final GuestController guestCtrl = Get.find();
  final DeliveryLocationController locationCtrl = Get.find();

  // Guest input controllers
  final TextEditingController firstNameCtrl = TextEditingController();
  final TextEditingController lastNameCtrl = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController phoneCtrl = TextEditingController();

  final RxString paymentField = 'Cash with Delivery'.obs;
  final RxBool allFieldsFilled = false.obs;

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  void initState() {
    super.initState();

    if (!widget.isGuest) {
      final user = _auth.currentUser;
      if (user != null) {
        _firestore.collection('users').doc(user.uid).get().then((doc) {
          if (doc.exists) {
            phoneCtrl.text = doc.data()?['mobile'] ?? '';
            addressController.text = guestCtrl.address.value;
            _checkAllFieldsFilled();
          }
        });
      }
    } else {
      // Prefill address for guests if available
      addressController.text = locationCtrl.address.value;
    }

    // Listen to changes to enable "Place Order" button
    addressController.addListener(_checkAllFieldsFilled);
    phoneCtrl.addListener(_checkAllFieldsFilled);
    firstNameCtrl.addListener(_checkAllFieldsFilled);
    lastNameCtrl.addListener(_checkAllFieldsFilled);
  }

  void _checkAllFieldsFilled() {
    if (widget.isGuest) {
      allFieldsFilled.value = firstNameCtrl.text.isNotEmpty &&
          lastNameCtrl.text.isNotEmpty &&
          addressController.text.isNotEmpty &&
          phoneCtrl.text.isNotEmpty;
    } else {
      allFieldsFilled.value =
          addressController.text.isNotEmpty && phoneCtrl.text.isNotEmpty;
    }
  }

  Future<void> _placeOrder() async {
    final user = widget.isGuest ? null : _auth.currentUser;

    double total = guestCtrl.cartItems
        .fold(0, (sum, item) => sum + (item.price * item.quantity));

    final orderData = {
      'userId': user?.uid ?? 'guest',
      'firstName': widget.isGuest ? firstNameCtrl.text : null,
      'lastName': widget.isGuest ? lastNameCtrl.text : null,
      'address': addressController.text,
      'lat': locationCtrl.selectedLocation.value.latitude,
      'lng': locationCtrl.selectedLocation.value.longitude,
      'items': guestCtrl.cartItems.map((e) {
        return {
          'title': e.title,
          'price': e.price,
          'quantity': e.quantity,
          'image': e.imageUrl,
        };
      }).toList(),
      'total': total,
      'paymentMethod': paymentField.value,
      'isGuest': widget.isGuest,
      'createdAt': FieldValue.serverTimestamp(),
    };

    await _firestore.collection('orders').add(orderData);

    Get.snackbar(
      "Order Placed",
      "Your order has been placed successfully!",
      snackPosition: SnackPosition.BOTTOM,
    );

    guestCtrl.cartItems.clear();
    Get.back();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEAF0F6),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1460A2),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        title: const Text("Checkout", style: TextStyle(color: Colors.white)),
      ),
      body: guestCtrl.cartItems.isEmpty
          ? const Center(
        child: Text(
          "No items in cart",
          style: TextStyle(color: Colors.grey),
        ),
      )
          : ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _sectionTitle("Delivery Address"),
          const SizedBox(height: 8),
          DeliveryMap(),
          const SizedBox(height: 12),
          _addressField(),
          const SizedBox(height: 16),
          if (widget.isGuest) ...[
            _sectionTitle("Guest Details"),
            const SizedBox(height: 8),
            _inputField("First Name", firstNameCtrl),
            const SizedBox(height: 8),
            _inputField("Last Name", lastNameCtrl),
            const SizedBox(height: 16),
          ],

          _inputField("Phone", phoneCtrl),
          const SizedBox(height: 16),

          _sectionTitle("Payment"),
          const SizedBox(height: 8),
          _paymentMethod(context),
          const SizedBox(height: 16),

          _sectionTitle("Order Summary"),
          const SizedBox(height: 8),
          _orderSummary(),
          const SizedBox(height: 24),
          _placeOrderButton(),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) =>
      Text(
        title,
        style: const TextStyle(
            fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black87),
      );

  Widget _inputField(String label, TextEditingController controller) =>
      Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        elevation: 2,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: TextField(
            controller: controller,
            decoration:
            InputDecoration(labelText: label, border: InputBorder.none),
          ),
        ),
      );

  Widget _addressField() =>
      Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        elevation: 2,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: TextField(
            controller: addressController,
            decoration: const InputDecoration(
              labelText: "Address",
              border: InputBorder.none,
            ),
          ),
        ),
      );

  Widget _paymentMethod(BuildContext context) =>
      Obx(() {
        IconData icon =
        paymentField.value == "Cash with Delivery" ? Icons.money : Icons
            .payment;
        return GestureDetector(
          onTap: () async {
            final result = await Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const PaymentMethodScreen()),
            );
            if (result != null && result is String) {
              paymentField.value =
              result == 'Cash' ? 'Cash with Delivery' : 'Already Paid';
              if (result == 'Credit Card') {
                Navigator.push(context,
                    MaterialPageRoute(
                        builder: (_) => const CreditCardScreen()));
              } else if (result == 'QR') {
                double total = guestCtrl.cartItems
                    .fold(0, (sum, item) => sum + (item.price * item.quantity));
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) =>
                            QRPaymentSelectionScreen(total: total)));
              }
            }
          },
          child: Card(
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14)),
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(paymentField.value),
                    Icon(icon, color: const Color(0xFF1460A2))
                  ]),
            ),
          ),
        );
      });

  Widget _orderSummary() {
    double total =
    guestCtrl.cartItems.fold(
        0, (sum, item) => sum + (item.price * item.quantity));
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            ...guestCtrl.cartItems
                .map((item) =>
                Row(
                  children: [
                    Text("${item.quantity} x ${item.title}"),
                    const Spacer(),
                    Text(
                        "\$${(item.price * item.quantity).toStringAsFixed(2)}"),
                  ],
                ))
                .toList(),
            const Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                    "Total", style: TextStyle(fontWeight: FontWeight.bold)),
                Text("\$${total.toStringAsFixed(2)}",
                    style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _placeOrderButton() =>
      Obx(() {
        return ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: allFieldsFilled.value
                ? const Color(0xFFB54A10)
                : Colors.grey,
            minimumSize: const Size(double.infinity, 50),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16)),
          ),
          onPressed: allFieldsFilled.value
              ? () async {
            // 1️⃣ Calculate total first
            double total = guestCtrl.cartItems.fold(
                0, (sum, item) => sum + (item.price * item.quantity));

            // 2️⃣ Make a copy of cart items before clearing
            final cartCopy = List.from(guestCtrl.cartItems);

            // 3️⃣ Save order to Firestore
            await _placeOrder();

            // 4️⃣ Navigate to QRPaymentConfirmationPage with total, user name, etc.
            Get.off(() =>
                QRPaymentConfirmationPage(
                  total: total,
                  currency: "\$",
                  // or your currency
                  paymentMethod: paymentField.value,
                  firstName: firstNameCtrl.text,
                  lastName: lastNameCtrl.text,
                ));

            // 5️⃣ Clear cart after navigation
            guestCtrl.cartItems.clear();
          }
              : null,
          child: const Text(
              "Place order", style: TextStyle(color: Colors.white)),
        );
      });
}