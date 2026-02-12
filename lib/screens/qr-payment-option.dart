import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'qr_payment_screen.dart';

class QRPaymentSelectionScreen extends StatelessWidget {
  final double total; // USD total from cart
  const QRPaymentSelectionScreen({required this.total, Key? key}) : super(key: key);

  // Conversion rate
  static const double usdToKhrRate = 4100; // 1 USD = 4100 KHR

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1460A2),
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
        ),
        title: const Text('Select Bank', style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF1460A2),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('banks').snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

          final banks = snapshot.data!.docs.map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            final qrImages = <String, String>{};
            if (data['qrImages'] != null) {
              (data['qrImages'] as Map<String, dynamic>).forEach((_, qrMap) {
                if (qrMap is Map) {
                  qrImages['KHR'] = qrMap['typeA'] ?? '';
                  qrImages['USD'] = qrMap['typeB'] ?? '';
                }
              });
            }

            return Bank(
              name: data['name'] ?? '',
              logoUrl: data['logoUrl'] ?? '',
              qrImages: qrImages,
            );
          }).toList();

          if (banks.isEmpty) return const Center(child: Text('No banks found', style: TextStyle(color: Colors.white)));

          return Padding(
            padding: const EdgeInsets.all(16),
            child: ListView.builder(
              itemCount: banks.length,
              itemBuilder: (context, index) {
                final bank = banks[index];
                return GestureDetector(
                  onTap: () => _showCurrencyOptions(context, bank),
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 10),
                    padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 6,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.network(
                            bank.logoUrl,
                            width: 50,
                            height: 50,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stack) => const Icon(Icons.error),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Text(
                            bank.name,
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                        ),
                        const Icon(Icons.arrow_forward_ios, size: 18, color: Colors.grey),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  void _showCurrencyOptions(BuildContext context, Bank bank) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(
            color: Color(0xFF1460A2),
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle bar
              Container(
                width: 60,
                height: 6,
                decoration: BoxDecoration(
                  color: Colors.white54,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              const SizedBox(height: 16),

              // Title
              const Text(
                'Choose Payment',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),

              // KHR card
              _currencyCard(
                label: 'Khmer (KHR)',
                qr: bank.qrImages['KHR'] ?? '',
                onTap: () {
                  final qr = bank.qrImages['KHR'] ?? '';
                  if (qr.isEmpty) return;

                  final totalInKhr = total * usdToKhrRate;

                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => QRPaymentScreen(
                        bank: bank.name,
                        currency: 'KHR',
                        total: totalInKhr,
                        qrImage: qr,
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),

              // USD card
              _currencyCard(
                label: 'Dollar (USD)',
                qr: bank.qrImages['USD'] ?? '',
                onTap: () {
                  final qr = bank.qrImages['USD'] ?? '';
                  if (qr.isEmpty) return;

                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => QRPaymentScreen(
                        bank: bank.name,
                        currency: 'USD',
                        total: total,
                        qrImage: qr,
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }

  Widget _currencyCard({
    required String label,
    required String qr,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white24),
          boxShadow: [
            BoxShadow(
              color: Colors.black26.withOpacity(0.15),
              blurRadius: 6,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            // QR thumbnail
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: Colors.white24,
                image: qr.isNotEmpty
                    ? DecorationImage(image: NetworkImage(qr), fit: BoxFit.cover)
                    : null,
              ),
              child: qr.isEmpty
                  ? const Icon(Icons.qr_code, color: Colors.white, size: 28)
                  : null,
            ),
            const SizedBox(width: 16),

            // Label
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                    color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),

            // Arrow
            const Icon(Icons.arrow_forward_ios, color: Colors.white70, size: 20),
          ],
        ),
      ),
    );
  }
}

class Bank {
  final String name;
  final String logoUrl;
  final Map<String, String> qrImages;

  Bank({
    required this.name,
    required this.logoUrl,
    required this.qrImages,
  });
}
