import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../screens/OrderDetailPage.dart';
import 'OrderDetailPageadmin.dart';

class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final CollectionReference orders =
    FirebaseFirestore.instance.collection('orders');

    return Scaffold(
      backgroundColor: const Color(0xFFEAF0F6),
      appBar: AppBar(
        automaticallyImplyLeading: false,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: orders.orderBy('createdAt', descending: true).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                "No orders yet.",
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            );
          }

          final orderDocs = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: orderDocs.length,
            itemBuilder: (context, index) {
              final orderSnapshot = orderDocs[index];
              final orderData = orderSnapshot.data() as Map<String, dynamic>;

              final total = (orderData['total'] ?? 0).toDouble();
              final paymentMethod =
                  orderData['paymentMethod'] ?? 'Cash with Delivery';
              final status =
              paymentMethod == 'Cash with Delivery' ? 'Pending' : 'Paid';
              final createdAt = orderData['createdAt'] != null
                  ? (orderData['createdAt'] as Timestamp).toDate()
                  : DateTime.now();
              final customerName = orderData['customerName'] ?? "N/A";
              final cartItems = orderData['cart'] as List<dynamic>? ?? [];

              return Card(
                margin: const EdgeInsets.symmetric(vertical: 8),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                elevation: 3,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Top row: Order ID and Paid/Pending
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Order ID: #${orderSnapshot.id.substring(0, 6)}",
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: status == 'Paid'
                                  ? Colors.green
                                  : Colors.orange,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              status,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold),
                            ),
                          )
                        ],
                      ),
                      const SizedBox(height: 8),

                      Text("Customer: $customerName",
                          style: const TextStyle(fontSize: 14)),
                      const SizedBox(height: 4),
                      Text("Payment: $paymentMethod",
                          style: const TextStyle(fontSize: 14)),
                      const SizedBox(height: 4),
                      Text(
                          "Date: ${createdAt.day}-${createdAt.month}-${createdAt.year}",
                          style:
                          const TextStyle(fontSize: 14, color: Colors.grey)),
                      const SizedBox(height: 12),

                      // Cart items preview
                      Column(
                        children: cartItems.map((item) {
                          final map = item as Map<String, dynamic>;
                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: map['imageUrl'] != ""
                                ? Image.network(
                              map['imageUrl'],
                              width: 50,
                              height: 50,
                              fit: BoxFit.cover,
                            )
                                : const Icon(Icons.local_drink),
                            title: Text("${map['title']} x${map['quantity']}"),
                            subtitle: Text(
                                "Sugar: ${map['sugar']} | Ice: ${map['preparation']}"),
                            trailing: Text(
                                "\$${((map['price'] ?? 0) * (map['quantity'] ?? 1)).toStringAsFixed(2)}"),
                          );
                        }).toList(),
                      ),

                      const SizedBox(height: 12),
                      // Total and View Details button
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text("\$${total.toStringAsFixed(2)}",
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 16)),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF1460A2),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                            ),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => OrderDetailadminPage(
                                    orderData: orderData,
                                    orderId: orderSnapshot.id,
                                  ),
                                ),
                              );
                            },
                            child: const Text(
                              "View Details",
                              style: TextStyle(color: Colors.white),
                            ),
                          )
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
