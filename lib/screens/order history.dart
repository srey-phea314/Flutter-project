import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'OrderDetailPage.dart';


class OrderHistoryPage extends StatelessWidget {
  const OrderHistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return Scaffold(
        backgroundColor: const Color(0xFFE8F0F8),
        appBar: _appBar(),
        body: const Center(
          child: Text(
            'You must be logged in to view orders.',
            style: TextStyle(color: Colors.black54, fontSize: 16),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFE8F0F8),
      appBar: _appBar(),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('orders')
            .where('userId', isEqualTo: user.uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFF1460A2)),
            );
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                'No orders yet.',
                style: TextStyle(color: Colors.black54, fontSize: 16),
              ),
            );
          }

          final orders = snapshot.data!.docs
              .map((doc) => doc.data() as Map<String, dynamic>)
              .where((order) => order['createdAt'] != null)
              .toList()
            ..sort((a, b) {
              final aTime = (a['createdAt'] as Timestamp).toDate();
              final bTime = (b['createdAt'] as Timestamp).toDate();
              return bTime.compareTo(aTime);
            });

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: orders.length,
            itemBuilder: (context, index) {
              return _orderCard(context, orders[index]);
            },
          );
        },
      ),
    );
  }

  AppBar _appBar() {
    return AppBar(
      backgroundColor: const Color(0xFF1460A2),
      elevation: 0,
      leading: const BackButton(color: Colors.white),
      centerTitle: true,
      title: const Text(
        'Order History',
        style: TextStyle(
            color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20),
      ),
    );
  }

  Widget _orderCard(BuildContext context, Map<String, dynamic> order) {
    final List items = order['items'] ?? [];
    final double total = (order['total'] ?? 0).toDouble();
    final Timestamp createdAt = order['createdAt'];
    final String date =
        "${createdAt.toDate().toLocal().day}/${createdAt.toDate().toLocal().month}/${createdAt.toDate().toLocal().year}";

    String firstItem = items.isNotEmpty ? items[0]['title'] : 'Order';
    int extraCount = items.length > 1 ? items.length - 1 : 0;

    String status = order['status'] ?? 'Delivered';
    Color statusColor = status == 'Delivered'
        ? Colors.green
        : status == 'Pending'
        ? Colors.orange
        : Colors.red;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => OrderDetailPage(order: order),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: items.isNotEmpty && items[0]['image'] != null
                  ? Image.network(
                items[0]['image'],
                height: 70,
                width: 70,
                fit: BoxFit.cover,
              )
                  : Container(
                height: 70,
                width: 70,
                color: Colors.grey[200],
                child: const Icon(
                  Icons.local_cafe,
                  color: Colors.grey,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    extraCount > 0 ? '$firstItem +$extraCount more' : firstItem,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Ordered on $date',
                    style: const TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      status,
                      style: TextStyle(
                          fontSize: 12,
                          color: statusColor,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
            Text(
              '\$${total.toStringAsFixed(2)}',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1460A2),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
