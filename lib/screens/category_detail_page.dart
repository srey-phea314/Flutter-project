import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:project2/screens/CartPage.dart';
import 'package:project2/screens/product-detail.dart';
import '../controllers/guest_controller.dart';

class CategoryDetailPage extends StatelessWidget {
  final String categoryId;
  final String categoryTitle;

  const CategoryDetailPage({
    super.key,
    required this.categoryId,
    required this.categoryTitle,
  });

  @override
  Widget build(BuildContext context) {
    final drinksRef = FirebaseFirestore.instance.collection('drinks');
    final GuestController guestCtrl = Get.find();

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: const Color(0xFF1460A2),
        elevation: 6,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          categoryTitle,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
            color: Colors.white,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: IconButton(
              icon: const Icon(Icons.shopping_cart, color: Colors.white),
              onPressed: () {
                Get.to(() => CartPage());
              },
            ),
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: drinksRef.where('categoryId', isEqualTo: categoryId).snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFF1460A2)),
            );
          }

          final docs = snapshot.data!.docs;
          if (docs.isEmpty) {
            return const Center(
              child: Text(
                "No drinks Yet",
                style: TextStyle(color: Colors.grey, fontSize: 16),
              ),
            );
          }

          return GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.84,
            ),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final data = docs[index].data()! as Map<String, dynamic>;
              final String id = docs[index].id;

              final String title = data['title']?.toString() ?? "No Title";
              final String? imageUrl = data['image']?.toString();
              final double price = (data['price'] is num)
                  ? (data['price'] as num).toDouble()
                  : 0;
              final double rating = (data['rating'] is num)
                  ? (data['rating'] as num).toDouble()
                  : 4.5;
              final String reviews = data['reviews']?.toString() ?? "0 Reviews";

              Widget imageWidget = (imageUrl != null && imageUrl.isNotEmpty)
                  ? Image.network(
                imageUrl,
                height: 100,
                width: 100,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, progress) {
                  if (progress == null) return child;
                  return const Center(
                    child: CircularProgressIndicator(color: Color(0xFF1460A2)),
                  );
                },
                errorBuilder: (context, error, stackTrace) => _placeholderImage(),
              )
                  : _placeholderImage();

              return Obx(() {
                final bool isFav = guestCtrl.favoriteDrinks.contains(id);

                return Stack(
                  children: [
                    GestureDetector(
                      onTap: () {
                        Get.to(() => ProductDetailPage(
                          drinkId: id,
                          title: title,
                          price: price.toStringAsFixed(2),
                          image: imageUrl ?? '',
                        ));
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          color: Colors.white,
                          boxShadow: const [
                            BoxShadow(
                              color: Colors.black12,
                              blurRadius: 6,
                              offset: Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 8),
                            Center(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: imageWidget,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              child: Text(
                                title,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 14),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                              child: Row(
                                children: [
                                  const SizedBox(width: 4),
                                  Text(rating.toStringAsFixed(1),
                                      style: const TextStyle(fontSize: 12)),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      '($reviews Reviews)',
                                      style: const TextStyle(
                                          fontSize: 10, color: Colors.grey),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 8),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    "\$${price.toStringAsFixed(2)}",
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                  Container(
                                    decoration: BoxDecoration(
                                      color: Colors.brown,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: IconButton(
                                      icon: const Icon(
                                        Icons.add,
                                        color: Colors.white,
                                        size: 18,
                                      ),
                                      onPressed: () async {
                                        await guestCtrl.addToCart(
                                          title,
                                          price,
                                          imageUrl ?? '',
                                        );
                                        Get.snackbar(
                                          "Added to Cart",
                                          "$title added",
                                          backgroundColor: Colors.black87,
                                          colorText: Colors.white,
                                          snackPosition: SnackPosition.TOP,
                                          duration: const Duration(seconds: 2),
                                        );
                                      },
                                      padding: const EdgeInsets.all(4),
                                      constraints: const BoxConstraints(),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: CircleAvatar(
                        radius: 14,
                        backgroundColor: Colors.white,
                        child: IconButton(
                          padding: EdgeInsets.zero,
                          icon: Icon(
                            isFav ? Icons.favorite : Icons.favorite_border,
                            color: Colors.red,
                            size: 18,
                          ),
                          onPressed: () async {
                            await guestCtrl.toggleFavorite(id);
                            final added = guestCtrl.favoriteDrinks.contains(id);
                            Get.snackbar(
                              added ? "Added" : "Removed",
                              "$title ${added ? "added to" : "removed from"} favorites",
                              snackPosition: SnackPosition.TOP,
                              backgroundColor: Colors.black26,
                              colorText: Colors.white,
                              margin: const EdgeInsets.all(10),
                              borderRadius: 10,
                              duration: const Duration(seconds: 2),
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                );
              });
            },
          );
        },
      ),
    );
  }

  Widget _placeholderImage() {
    return Container(
      height: 100,
      width: 100,
      color: Colors.grey[300],
      child: const Icon(Icons.image, color: Colors.white, size: 32),
    );
  }
}
