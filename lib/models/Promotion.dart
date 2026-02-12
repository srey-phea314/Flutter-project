class Promotion {
  final String id;
  final String title;
  final String distance;
  final String price;
  final String discount;
  final String? image;
  final String? otherImage;
  final String deliveryPrice;

  Promotion({
    required this.id,
    required this.title,
    required this.distance,
    required this.price,
    required this.discount,
    this.image,
    this.otherImage,
    required this.deliveryPrice,
  });

  factory Promotion.fromMap(String id, Map<String, dynamic> data) {
    return Promotion(
      id: id,
      title: data['title'] ?? "",
      distance: data['distance'] ?? "",
      price: data['price']?.toString() ?? "",
      discount: data['discount']?.toString() ?? "0",
      image: data['image'],
      otherImage: data['otherImage'],
      deliveryPrice: data['deliveryprice']?.toString() ?? "",
    );
  }
}
