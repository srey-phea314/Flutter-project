import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../controllers/drinks_controller.dart';
import '../controllers/promotions_controller.dart';
import '../controllers/guest_controller.dart';
import '../bottomnavigation/navigations.dart';
import 'promotion_detail.dart';
import 'CartPage.dart';

class FavoritesPage extends StatefulWidget {
  const FavoritesPage({Key? key}) : super(key: key);

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  final DrinksController drinksCtrl = Get.find();
  final PromotionsController promoCtrl = Get.find();
  final GuestController guestCtrl = Get.find();

  final RxBool isShop = true.obs;

  // ================= IMAGE HELPER =================
  Widget buildImage(String? image,
      {double w = double.infinity, double h = double.infinity}) {
    if (image == null || image.isEmpty) {
      return Container(
        width: w,
        height: h,
        color: Colors.grey[300],
        child: const Icon(Icons.image),
      );
    }

    if (image.startsWith('http')) {
      return CachedNetworkImage(
        imageUrl: image,
        width: w,
        height: h,
        fit: BoxFit.cover,
        placeholder: (_, __) => Container(color: Colors.grey[300]),
        errorWidget: (_, __, ___) =>
            Container(color: Colors.grey[300], child: const Icon(Icons.error)),
      );
    }

    return Image.asset(image, width: w, height: h, fit: BoxFit.cover);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1460A2),

      // ================= APP BAR =================
      appBar: AppBar(
        backgroundColor: const Color(0xFF1460A2),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.off(() => Navigations()),
        ),
        title: const Text("Favorite", style: TextStyle(color: Colors.white)),
        actions: [
          IconButton(
            icon: const Icon(Icons.shopping_bag_outlined, color: Colors.white),
            onPressed: () => Get.to(() => CartPage()),
          ),
        ],
      ),

      // ================= BODY =================
      body: Column(
        children: [
          // ---------- TABS ----------
          Container(
            color: const Color(0xFF1460A2),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => isShop.value = true,
                        child: Obx(() => Text(
                          "Shops",
                          style: TextStyle(
                            color: isShop.value
                                ? Colors.white
                                : Colors.white70,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        )),
                      ),
                    ),
                    Expanded(
                      child: TextButton(
                        onPressed: () => isShop.value = false,
                        child: Obx(() => Text(
                          "Drinks",
                          style: TextStyle(
                            color: isShop.value
                                ? Colors.white70
                                : Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        )),
                      ),
                    ),
                  ],
                ),
                Obx(() => Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 3,
                        color:
                        isShop.value ? Colors.white : Colors.transparent,
                      ),
                    ),
                    Expanded(
                      child: Container(
                        height: 3,
                        color:
                        isShop.value ? Colors.transparent : Colors.white,
                      ),
                    ),
                  ],
                )),
              ],
            ),
          ),

          // ---------- CONTENT ----------
          Expanded(
            child: Obx(() {
              // ================= SHOP FAVORITES =================
              if (isShop.value) {
                final shops = promoCtrl.promotions
                    .where((p) =>
                    guestCtrl.favoritePromotions.contains(p.id))
                    .toList();

                if (shops.isEmpty) {
                  return const Center(
                    child: Text(
                      "No shop favorites yet",
                      style: TextStyle(color: Colors.white, fontSize: 18),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: shops.length,
                  itemBuilder: (_, i) {
                    final promo = shops[i];
                    final image = promo.otherImage ?? promo.image ?? '';

                    final isFav =
                    guestCtrl.favoritePromotions.contains(promo.id);

                    return GestureDetector(
                      onTap: () {
                        Get.to(() => PromotionDetailPage(
                          promotionId: promo.id,
                          title: promo.title,
                          price: promo.price ?? '0',
                          distance: promo.distance ?? '',
                          image: promo.image ?? '',
                          otherImage: promo.otherImage,
                        ));
                      },
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        height: 220,
                        child: Stack(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(20),
                              child: buildImage(image),
                            ),

                            // Favorite Icon
                            Positioned(
                              top: 12,
                              right: 12,
                              child: GestureDetector(
                                onTap: () =>
                                    guestCtrl.toggleFavoritePromotion(promo.id),
                                child: CircleAvatar(
                                  backgroundColor: Colors.white,
                                  child: Icon(
                                    isFav
                                        ? Icons.favorite
                                        : Icons.favorite_border,
                                    color: Colors.red,
                                  ),
                                ),
                              ),
                            ),

                            // Info
                            Positioned(
                              left: 0,
                              right: 0,
                              bottom: 0,
                              child: Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.55),
                                  borderRadius: const BorderRadius.only(
                                    bottomLeft: Radius.circular(20),
                                    bottomRight: Radius.circular(20),
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      promo.title,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Row(
                                      children: [
                                        const Icon(Icons.delivery_dining,
                                            color: Colors.white, size: 18),
                                        const SizedBox(width: 6),
                                        Text(
                                          promo.price ?? "\$0.5",
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 16,
                                          ),
                                        ),
                                        const Spacer(),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 8, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: Colors.red,
                                            borderRadius:
                                            BorderRadius.circular(12),
                                          ),
                                          child: Text(
                                            "${promo.discount ?? '25'}% OFF",
                                            style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 12),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              }

              // ================= DRINK FAVORITES =================
              final drinks = drinksCtrl.drinks
                  .where(
                      (d) => guestCtrl.favoriteDrinks.contains(d.id))
                  .toList();

              if (drinks.isEmpty) {
                return const Center(
                  child: Text(
                    "No drink favorites yet",
                    style: TextStyle(color: Colors.white, fontSize: 18),
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: drinks.length,
                itemBuilder: (_, i) {
                  final drink = drinks[i];
                  final isFav =
                  guestCtrl.favoriteDrinks.contains(drink.id);

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child:
                          buildImage(drink.image, w: 80, h: 80),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [
                              Text(
                                drink.title,
                                style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 4),
                              Text(drink.category),
                              const SizedBox(height: 4),
                              Text(drink.price),
                            ],
                          ),
                        ),
                        Column(
                          children: [
                            GestureDetector(
                              onTap: () =>
                                  guestCtrl.toggleFavorite(drink.id),
                              child: Icon(
                                isFav
                                    ? Icons.favorite
                                    : Icons.favorite_border,
                                color: Colors.red,
                              ),
                            ),
                            const SizedBox(height: 12),
                            GestureDetector(
                              onTap: () async {
                                final price = double.tryParse(
                                    drink.price.replaceAll('\$', '')) ??
                                    0;
                                await guestCtrl.addToCart(
                                    drink.title, price, drink.image);
                                Get.snackbar(
                                  "Added",
                                  "${drink.title} added to cart",
                                  backgroundColor: Colors.black87,
                                  colorText: Colors.white,
                                );
                              },
                              child: const Icon(Icons.add_circle,
                                  color: Colors.brown),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }
}
