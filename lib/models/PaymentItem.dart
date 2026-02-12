// models.dart
class PaymentItem {
  final String title;
  final String subtitle;
  final double price;
  final List<PaymentItem>? children;

  PaymentItem({
    required this.title,
    this.subtitle = '',
    required this.price,
    this.children,
  });
}

class Transaction {
  final String payerName;
  final String payerAccount;
  final String receiverName;
  final String receiverAccount;
  final List<PaymentItem> items;
  final double total;
  final String currency;
  final bool paid;

  Transaction({
    required this.payerName,
    required this.payerAccount,
    required this.receiverName,
    required this.receiverAccount,
    required this.items,
    required this.total,
    required this.currency,
    this.paid = false,
  });
}

class Bank {
  final String name;
  final String logoUrl;
  final Map<String, String> qrImages;

  Bank({required this.name, required this.logoUrl, required this.qrImages});
}
