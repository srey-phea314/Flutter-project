import 'package:flutter/material.dart';

class QRPaymentScreen extends StatelessWidget {
  final String bank;
  final String currency;
  final double total;
  final String qrImage;

  const QRPaymentScreen({
    Key? key,
    required this.bank,
    required this.currency,
    required this.total,
    required this.qrImage,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1460A2),
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios),
          color: Colors.white,
        ),
        title: Text('$bank - $currency Payment', style: const TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF1460A2),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
              child: Center(
                child: qrImage.isNotEmpty
                    ? Image.network(qrImage, width: 400, height: 400, fit: BoxFit.contain)
                    : const Icon(Icons.qr_code, size: 100, color: Colors.grey),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Scan this QR to pay ${total.toStringAsFixed(2)} $currency',
              style: const TextStyle(color: Colors.white, fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {

                Navigator.pop(context, 'Already Paid');
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFB54A10),
                minimumSize: const Size(220, 45),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Confirm Payment', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}
