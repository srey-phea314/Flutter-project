import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class OrderNotificationPage extends StatelessWidget {
  const OrderNotificationPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Order Notifications',style: TextStyle(color: Colors.white),),
        backgroundColor: const Color(0xFF1460A2),
        iconTheme:IconThemeData(
          color: Colors.white
        )
      ),
      body: user == null
          ? const Center(child: Text('Login to see notifications'))
          : StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('order_notifications')
            .where('userId', isEqualTo: user.uid)
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final docs = snapshot.data!.docs;
          if (docs.isEmpty) {
            return const Center(child: Text('No notifications'));
          }
          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final data = docs[index].data() as Map<String, dynamic>;
              return ListTile(
                leading: const Icon(Icons.notifications),
                title: Text(data['message'] ?? 'Order update'),
                subtitle: Text('Order ID: ${data['orderId'] ?? 'N/A'}'),
                onTap: () async {
                  // Mark as read
                  await docs[index].reference.update({'read': true});
                },
              );
            },
          );
        },
      ),
    );
  }
}
