import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class OrderDetailadminPage extends StatelessWidget {
  final Map<String, dynamic> orderData;
  final String orderId;

  const OrderDetailadminPage({
    super.key,
    required this.orderData,
    required this.orderId,
  });

  @override
  Widget build(BuildContext context) {
    final total = (orderData['total'] ?? 0).toDouble();
    final paymentMethod = orderData['paymentMethod'] ?? 'Cash';
    final customerName = orderData['customerName'] ?? 'N/A';

    final Timestamp? ts = orderData['createdAt'] as Timestamp?;
    final createdAt = ts != null ? ts.toDate() : DateTime.now();

    final List<Map<String, dynamic>> cartItems =
    (orderData['cart'] as List<dynamic>? ?? [])
        .map((e) => e as Map<String, dynamic>)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Order Details"),
        backgroundColor: const Color(0xFF1460A2),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Order ID: #${orderId.substring(0, 6)}",
                style: const TextStyle(
                    fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 8),
            Text("Customer: $customerName"),
            Text("Payment: $paymentMethod"),
            Text(
                "Date: ${createdAt.day}-${createdAt.month}-${createdAt.year}"),
            const Divider(height: 24),

            const Text("Items",
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),

            Expanded(
              child: cartItems.isEmpty
                  ? const Center(child: Text("No items"))
                  : ListView.builder(
                itemCount: cartItems.length,
                itemBuilder: (context, index) {
                  final item = cartItems[index];
                  return ListTile(
                    leading: item['imageUrl'] != null &&
                        item['imageUrl'] != ""
                        ? Image.network(
                      item['imageUrl'],
                      width: 50,
                      height: 50,
                      fit: BoxFit.cover,
                    )
                        : const Icon(Icons.local_drink),
                    title: Text(
                        "${item['title']} x${item['quantity']}"),
                    subtitle: Text(
                        "Sugar: ${item['sugar']} | Ice: ${item['preparation']}"),
                    trailing: Text(
                      "\$${((item['price'] ?? 0) * (item['quantity'] ?? 1)).toStringAsFixed(2)}",
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 8),
            Text(
              "Total: \$${total.toStringAsFixed(2)}",
              style:
              const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}
