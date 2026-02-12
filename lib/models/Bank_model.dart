import 'package:cloud_firestore/cloud_firestore.dart';

class Bank {
  final String name;
  final String logoUrl;
  final List<String> currencies;
  final Map<String, Map<String, String>> qrImages; // notice Map<String, Map>

  Bank({
    required this.name,
    required this.logoUrl,
    required this.currencies,
    required this.qrImages,
  });

  factory Bank.fromDoc(DocumentSnapshot doc) {
    final rawQr = doc['qrImages'] ?? {};
    final Map<String, Map<String, String>> qrMap = {};
    rawQr.forEach((key, value) {
      qrMap[key] = Map<String, String>.from(value);
    });

    return Bank(
      name: doc['name'] ?? '',
      logoUrl: doc['logoUrl'] ?? '',
      currencies: List<String>.from(doc['currencies'] ?? []),
      qrImages: qrMap,
    );
  }
}
