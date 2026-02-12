import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../controllers/drinks_controller.dart';
import '../controllers/promotions_controller.dart';
import '../controllers/guest_controller.dart';
import '../controllers/navigation_controller.dart';
import '../controllers/search_controller.dart';

import 'OtherDrinkCard.dart';
import 'PromotionCard.dart';
import 'Search.dart';
import 'SpecialDrink.dart';
import 'cards.dart';
import 'header_row.dart';
import 'product-detail.dart';
import 'promotion_detail.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final DrinksController ctrl = Get.find<DrinksController>();
  final PromotionsController promoCtrl = Get.find<PromotionsController>();
  final GuestController guestCtrl = Get.find<GuestController>();
  final NavigationController navCtrl = Get.find<NavigationController>();
  late final AppSearchController searchCtrl;

  @override
  void initState() {
    super.initState();
    searchCtrl = Get.isRegistered<AppSearchController>()
        ? Get.find<AppSearchController>()
        : Get.put(AppSearchController());
    searchCtrl.fetchAllItems();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1460A2),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with profile
              HeaderRow(guestCtrl: guestCtrl),
              const SizedBox(height: 20),

              // Hero text
              const Text(
                'Find your best\nDrink for your taste',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 20),

              // Search bar
              GestureDetector(
                onTap: () {
                  Get.to(() => const SearchPage());
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white24),
                  ),
                  child: Row(
                    children: const [
                      Icon(Icons.search, color: Colors.white),
                      SizedBox(width: 10),
                      Text(
                        "Find your drink...",
                        style: TextStyle(color: Colors.white70, fontSize: 16),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Categories
              const Text(
                'Categories',
                style: TextStyle(
                    fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 100,
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('categories')
                      .orderBy('createdAt', descending: true)
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return const Center(
                        child: CircularProgressIndicator(color: Colors.white),
                      );
                    }
                    final docs = snapshot.data!.docs;
                    if (docs.isEmpty) {
                      return const Center(
                        child: Text(
                          "No categories yet",
                          style: TextStyle(color: Colors.white70),
                        ),
                      );
                    }
                    return ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: docs.length,
                      itemBuilder: (context, index) {
                        final data = docs[index].data() as Map<String, dynamic>;
                        return CategoryCard(
                          title: data['title'] ?? "No Title",
                          image: data['image'] ?? "",
                          categoryId: docs[index].id,
                        );
                      },
                    );
                  },
                ),
              ),

              const SizedBox(height: 25),

              // Special Drinks
              const Text(
                'Special Drinks',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 15),
              SizedBox(
                height: 290,
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('special_drinks')
                      .orderBy('createdAt', descending: true)
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return const Center(
                        child: CircularProgressIndicator(color: Colors.white),
                      );
                    }
                    final docs = snapshot.data!.docs;
                    if (docs.isEmpty) {
                      return const Center(
                        child: Text(
                          "No special drinks yet",
                          style: TextStyle(color: Colors.white70),
                        ),
                      );
                    }

                    return ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: docs.length,
                      itemBuilder: (context, index) {
                        final data = docs[index].data() as Map<String, dynamic>;
                        final priceStr = (data['price'] ?? 0).toString();
                        final rating =
                            double.tryParse(data['rating']?.toString() ?? "4.3") ?? 4.3;
                        final reviews = int.tryParse(
                            data['reviews']?.toString().replaceAll(RegExp(r'[^0-9]'), '') ?? "0") ??
                            0;

                        return SpecialDrinkCard(
                          id: docs[index].id,
                          guestCtrl: guestCtrl,
                          title: data['title'] ?? 'No Title',
                          price: priceStr,
                          rating: rating,
                          reviews: reviews,
                          imageUrl: data['image'] ?? '',
                          onTap: () {
                            Get.to(() => ProductDetailPage(
                              drinkId: docs[index].id, // pass document ID
                              title: data['title'] ?? 'No Title',
                              price: priceStr,
                              image: data['image'] ?? '',
                            ));
                          },
                          onAdd: () async {
                            await guestCtrl.addToCart(
                              data['title'] ?? 'No Title',
                              double.tryParse(priceStr) ?? 0,
                              data['image'] ?? '',
                            );
                            Get.snackbar(
                              "Added to Cart",
                              "${data['title']} added to your cart",
                              snackPosition: SnackPosition.TOP,
                              backgroundColor: Colors.black26,
                              colorText: Colors.white,
                            );
                          },
                        );
                      },
                    );
                  },
                ),
              ),

              const SizedBox(height: 25),

              // Promotions
              const Text(
                "Promotion",
                style: TextStyle(
                    fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(height: 12),
              Obx(() {
                final promos = promoCtrl.promotions;
                if (promos.isEmpty) {
                  return const Center(
                    child: Text(
                      "No promotions yet",
                      style: TextStyle(color: Colors.white70),
                    ),
                  );
                }

                return SizedBox(
                  height: 160,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: promos.length,
                    itemBuilder: (context, index) {
                      final promo = promos[index];
                      final isFav = guestCtrl.favoritePromotions.contains(promo.id);

                      return PromotionCard(
                        title: promo.title,
                        distance: promo.distance ?? '',
                        price: promo.price ?? '0',
                        discount: promo.discount ?? '0',
                        image: promo.image ?? '',
                        isFavorite: isFav,
                        onFavoriteToggle: () async {
                          await guestCtrl.toggleFavoritePromotion(promo.id);
                          Get.snackbar(
                            "Favorites Updated",
                            "${promo.title} updated",
                            snackPosition: SnackPosition.TOP,
                            backgroundColor: Colors.black87,
                            colorText: Colors.white,
                          );
                        },
                        onCardTap: () {
                          Get.to(() => PromotionDetailPage(
                            promotionId: promo.id,
                            title: promo.title,
                            price: promo.price ?? '0',
                            distance: promo.distance ?? '',
                            image: promo.image ?? '',
                            otherImage: promo.otherImage,
                          ));
                        },
                      );
                    },
                  ),
                );
              }),

              const SizedBox(height: 25),

              // Best Seller
              const Text(
                "Best Seller",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 10),
              StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('other_drinks')
                    .orderBy('createdAt', descending: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const Center(
                      child: Text(
                        "No best seller drinks yet",
                        style: TextStyle(color: Colors.white70),
                      ),
                    );
                  }
                  final docs = snapshot.data!.docs;

                  double parsePrice(dynamic value) {
                    if (value is num) return value.toDouble();
                    if (value is String) return double.tryParse(value) ?? 0.0;
                    return 0.0;
                  }

                  return Column(
                    children: docs.map((doc) {
                      final data = doc.data()! as Map<String, dynamic>;
                      final title = data['title']?.toString() ?? 'No Title';
                      final image = data['image']?.toString() ?? '';
                      final price = parsePrice(data['price']).toStringAsFixed(2);
                      final deliveryPrice = parsePrice(data['deliveryprice']).toStringAsFixed(2);
                      final distance = data['distance']?.toString() ?? '0';

                      return Obx(() {
                        final isFav = guestCtrl.favoriteDrinks.contains(doc.id);

                        return OtherDrinkCard(
                          title: title,
                          image: image.isNotEmpty ? image : "https://via.placeholder.com/150",
                          price: price,
                          distance: distance,
                          deliveryprice: deliveryPrice,
                          isFavorite: isFav,
                          onTap: () {
                            Get.to(() => ProductDetailPage(
                              drinkId: doc.id,
                              title: title,
                              price: price,
                              image: image,
                            ));
                          },
                          onFavoriteToggle: () async {
                            await guestCtrl.toggleFavorite(doc.id);
                            final currentlyFav = guestCtrl.favoriteDrinks.contains(doc.id);
                            Get.snackbar(
                              currentlyFav ? "Added to Favorites" : "Removed from Favorites",
                              "$title ${currentlyFav ? 'added' : 'removed'}",
                              snackPosition: SnackPosition.TOP,
                              backgroundColor: Colors.black87,
                              colorText: Colors.white,
                              duration: const Duration(seconds: 2),
                            );
                          },
                        );
                      });
                    }).toList(),
                  );
                },
              ),
              const SizedBox(height: 25),

            ],
          ),
        ),
      ),
    );
  }
}
