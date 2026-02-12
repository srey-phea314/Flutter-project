import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../controllers/guest_controller.dart';
import 'CartPage.dart';

class PromotionDetailPage extends StatelessWidget {
  final String promotionId;
  final String title;
  final String image;
  final String? otherImage;
  final String price;
  final String distance;

  PromotionDetailPage({
    super.key,
    required this.promotionId,
    required this.title,
    required this.price,
    required this.distance,
    required this.image,
    this.otherImage,
  });

  final GuestController guestCtrl = Get.find<GuestController>();

  String get coverImage =>
      (otherImage != null && otherImage!.isNotEmpty) ? otherImage! : image;
  String get profileImage => image;

  final String description =
      "Experience the rich flavors of our carefully crafted drinks. "
      "Made from the finest ingredients, each cup is designed to refresh, energize, and delight you.";

  final double rating = 4.5;
  final int reviewCount = 124;

  Widget _image(String img,
      {double? height, double? width, BoxFit fit = BoxFit.cover}) {
    if (img.startsWith('http')) {
      return CachedNetworkImage(
        imageUrl: img,
        width: width ?? double.infinity,
        height: height,
        fit: fit,
        placeholder: (_, __) => Container(color: Colors.grey.shade200),
        errorWidget: (_, __, ___) =>
        const Icon(Icons.broken_image, size: 50, color: Colors.grey),
      );
    }
    return Image.asset(
      img,
      width: width ?? double.infinity,
      height: height,
      fit: fit,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade200,
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Column(
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    ClipPath(
                      clipper: CurvedClipper(),
                      child: _image( coverImage, height: 330, fit: BoxFit.cover),
                    ),
                    Container(
                      height: 300,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.black.withOpacity(0.25),
                            Colors.transparent
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: -65,
                      left: 0,
                      right: 0,
                      child: CircleAvatar(
                        radius: 65,
                        backgroundColor: Colors.white,
                        child: ClipOval(
                          child: _image(profileImage, height: 130, width: 130),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 70),
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 12,
                        offset: const Offset(0, 6),
                      )
                    ],
                  ),
                  child: Column(
                    children: [
                      Text(title,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              fontSize: 26, fontWeight: FontWeight.bold)),
                 const SizedBox(height: 12),
                      Text(description,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.grey, fontSize: 14)),
                      const SizedBox(height: 5),
                      _distanceBadge(),
                      const SizedBox(height:15),
                      _section("Popular"),
                      const SizedBox(height: 15),
                      _section("New", vertical: true),
                      const SizedBox(height: 5),
                      _section("Menu"),
                      SizedBox(height: 20,)
                    ],
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: 40,
            left: 16,
            right: 16,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Back Button
                CircleAvatar(
                  backgroundColor: Colors.white,
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.black),
                    onPressed: () => Get.back(),
                  ),
                ),
                // Favorite & Cart Icons
                Row(
                  children: [
                    Obx(() {
                      final isFav = guestCtrl.favoritePromotions.contains(promotionId);
                      return GestureDetector(
                        onTap: () {
                          guestCtrl.toggleFavoritePromotion(promotionId);
                          Get.snackbar(
                            isFav ? "Removed from Favorites" : "Added to Favorites",
                            title,
                            snackPosition: SnackPosition.TOP,
                          );
                        },
                        child: CircleAvatar(
                          backgroundColor: Colors.white,
                          radius: 20,
                          child: Icon(
                            isFav ? Icons.favorite : Icons.favorite_border,
                            color: Colors.red,
                          ),
                        ),
                      );
                    }),
                    const SizedBox(width: 12),
                    _iconButton(Icons.shopping_cart, () => Get.to(() => CartPage())),
                  ],
                )
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _iconButton(IconData icon, VoidCallback onTap) => GestureDetector(
    onTap: onTap,
    child: CircleAvatar(
      backgroundColor: Colors.white,
      radius: 20,
      child: Icon(icon, color: Colors.black, size: 22),
    ),
  );

  Widget _distanceBadge() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.brown.shade50,
              shape: BoxShape.circle,
              boxShadow: const [
                BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3))
              ],
            ),
            child: const Icon(Icons.delivery_dining, color: Colors.brown, size: 26),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.brown.shade100,
              borderRadius: BorderRadius.circular(30),
              boxShadow: const [
                BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3))
              ],
            ),
            child: Text(
              '$distance Mins - Coffee',
              style: const TextStyle(
                  fontWeight: FontWeight.bold, fontSize: 14, color: Colors.brown),
            ),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.red.shade100,
              borderRadius: BorderRadius.circular(30),
              boxShadow: const [
                BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3))
              ],
            ),
            child: const Text(
              "Free Delivery for first order",
              style: TextStyle(
                  fontWeight: FontWeight.bold, fontSize: 12, color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  Widget _section(String name, {bool vertical = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('promotions')
              .doc(promotionId)
              .collection('products')
              .snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
            final docs = snapshot.data!.docs;
            if (docs.isEmpty) return const Text("No products found");

            final items = docs.map((doc) {
              final data = doc.data() as Map<String, dynamic>;
              return {
                'id': doc.id,
                'title': data['title'] ?? 'No title',
                'image': data['image'] ?? '',
                'price': (data['price'] ?? '0').toString(),
                'category': data['category'] ?? 'Menu',
                'rating': (data['rating'] ?? 4.5).toDouble(),
                'reviews': (data['reviews'] ?? 24).toInt(),
              };
            }).where((item) => item['category'] == name).toList();

            if (items.isEmpty) return const Text("No products in this section");

            if (vertical) {
              return ListView.separated(
                physics: const NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                itemCount: items.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final item = items[index];
                  return _verticalCard(
                    item['id'],
                    item['title'],
                    item['image'],
                    price: item['price'],
                    rating: item['rating'],
                    reviews: item['reviews'],
                  );
                },
              );
            }

            return SizedBox(
              height: 250,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: items.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final item = items[index];
                  return _horizontalCard(
                    item['id'],
                    item['title'],
                    item['image'],
                    price: item['price'],
                    rating: item['rating'],
                    reviews: item['reviews'],
                  );
                },
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _horizontalCard(String id, String title, String img,
      {required String price, double rating = 4.5, int reviews = 24}) {
    return Container(
      width: 160,
      decoration: BoxDecoration(
        color: Colors.lightBlue[50],
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 3))],
      ),
      padding: const EdgeInsets.all(12),
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: _image(img, height: 110, width: 110)),
              const SizedBox(height: 6),
              Text(title,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.star, color: Colors.amber[600], size: 16),
                  const SizedBox(width: 2),
                  Text(rating.toString(),
                      style: const TextStyle(
                          fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(width: 4),
                  Text("( $reviews Reviews)",
                      style: const TextStyle(fontSize: 12, color: Colors.grey)),
                ],
              ),
              const SizedBox(height: 6),
              Text("Price: $price",
                  style: const TextStyle(
                      color: Colors.brown, fontWeight: FontWeight.bold)),
            ],
          ),
          Positioned(
            bottom: 0,
            right: 0,
            child: GestureDetector(
              onTap: () async {
                double parsedPrice = double.tryParse(price) ?? 0.0;
                await guestCtrl.addToCart(title, parsedPrice, img);
                Get.snackbar("Added to Cart", "$title added to your cart",
                    snackPosition: SnackPosition.TOP,
                    backgroundColor: Colors.black26,
                    colorText: Colors.white);
              },
              child: Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.brown,
                  borderRadius: BorderRadius.circular(5),
                ),
                child: const Icon(Icons.add, color: Colors.white, size: 20),
              ),
            ),
          ),
        ],
      ),
    );
  }
  Widget _verticalCard(String id, String title, String img,
      {required String price, double rating = 4.5, int reviews = 24}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.lightBlue[50],
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3))
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(14),
        leading: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: _image(img, height: 70, width: 70, fit: BoxFit.cover)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(Icons.star, color: Colors.amber[600], size: 14),
                const SizedBox(width: 2),
                Text(rating.toString(),
                    style: const TextStyle(
                        fontSize: 12, fontWeight: FontWeight.bold)),
                const SizedBox(width: 4),
                Text("($reviews Reviews)",
                    style: const TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ),
            const SizedBox(height: 4),
            Text("Price: $price",style: TextStyle(color: Colors.black,fontWeight: FontWeight.bold),),
          ],
        ),
        trailing: GestureDetector(
          onTap: () async {
            double parsedPrice = double.tryParse(price) ?? 0.0;
            await guestCtrl.addToCart(title, parsedPrice, img);
            Get.snackbar("Added to Cart", "$title added to your cart",
                snackPosition: SnackPosition.TOP,
                backgroundColor: Colors.black26,
                colorText: Colors.white);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
            decoration: BoxDecoration(
              color: Colors.brown,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.add, color: Colors.white, size: 20),
          ),
        ),
      ),
    );
  }
}

class CurvedClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height - 50);
    path.quadraticBezierTo(size.width / 2, size.height + 40, size.width, size.height - 60);
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
