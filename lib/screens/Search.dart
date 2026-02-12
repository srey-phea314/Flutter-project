import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/search_controller.dart';
import '../controllers/guest_controller.dart';
import 'product-detail.dart';
import 'promotion_detail.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  late final AppSearchController searchCtrl;
  final GuestController guestCtrl = Get.find<GuestController>();
  final TextEditingController _searchController = TextEditingController();

  final List<String> suggestions = [
    "Espresso",
    "Matcha",
    "Latte",
    "Americano",
    "Cappuccino",
    "Milk Tea"
  ];

  @override
  void initState() {
    super.initState();
    searchCtrl = Get.isRegistered<AppSearchController>()
        ? Get.find<AppSearchController>()
        : Get.put(AppSearchController());
    searchCtrl.fetchAllItems();
  }

  void _onSearch(String query) {
    if (query.trim().isEmpty) return;
    searchCtrl.search(query);
    searchCtrl.addToHistory(query);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1460A2),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1460A2),
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
        title: TextField(
          controller: _searchController,
          onSubmitted: (value) => _onSearch(value),
          style: const TextStyle(color: Colors.white),
          cursorColor: Colors.white,
          decoration: InputDecoration(
            hintText: "search...",
            hintStyle: const TextStyle(color: Colors.white54),
            suffixIcon: IconButton(
              icon: const Icon(Icons.search, color: Colors.white),
              onPressed: () => _onSearch(_searchController.text),
            ),
            border: InputBorder.none,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Suggestions",
              style: TextStyle(
                  fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: suggestions.map((s) {
                return GestureDetector(
                  onTap: () {
                    _searchController.text = s;
                    _onSearch(s);
                  },
                  child: Chip(
                    backgroundColor: Colors.white24,
                    label: Text(s, style: const TextStyle(color: Colors.white)),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            Obx(() {
              final history = searchCtrl.history;
              if (history.isEmpty) return const SizedBox.shrink();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "History",
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white),
                      ),
                      TextButton(
                        onPressed: searchCtrl.clearHistory,
                        child: const Text(
                          "Clear all",
                          style: TextStyle(color: Colors.white70),
                        ),
                      ),
                    ],
                  ),
                  Column(
                    children: history.map((h) {
                      return ListTile(
                        title: Text(h, style: const TextStyle(color: Colors.white)),
                        leading: const Icon(Icons.history, color: Colors.white70),
                        onTap: () {
                          _searchController.text = h;
                          _onSearch(h);
                        },
                      );
                    }).toList(),
                  )
                ],
              );
            }),
            const SizedBox(height: 20),
            const Text(
              "Results",
              style: TextStyle(
                  fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            Obx(() {
              final results = searchCtrl.filteredItems;
              if (results.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.all(12),
                  child: Text(
                    "No items found",
                    style: TextStyle(color: Colors.white70),
                  ),
                );
              }
              return Column(
                children: results.map((item) {
                  final type = item['type'];
                  final id = item['id'];
                  final data = item['data'] as Map<String, dynamic>? ?? {};

                  return ListTile(
                    title: Text(item['name'], style: const TextStyle(color: Colors.white)),
                    subtitle: Text(data['type'] ?? '', style: const TextStyle(color: Colors.white70)),
                    trailing: type == 'drink'
                        ? Obx(() {
                      final isFav = guestCtrl.favoriteDrinks.contains(id);
                      return IconButton(
                        icon: Icon(
                          isFav ? Icons.favorite : Icons.favorite_border,
                          color: Colors.redAccent,
                        ),
                        onPressed: () => guestCtrl.toggleFavorite(id),
                      );
                    })
                        : null,
                    onTap: () {
                      if (type == 'promotion') {
                        Get.to(() => PromotionDetailPage(
                          promotionId: id,
                          title: item['name'],
                          price: data['price']?.toString() ?? '0',
                          distance: data['distance'] ?? '',
                          image: data['image'] ?? '',
                          otherImage: data['otherImage'],
                        ));
                      } else {
                        Get.to(() => ProductDetailPage(
                          drinkId: id,
                          title: item['name'],
                          price: data['price']?.toString() ?? '0',
                          image: data['image'] ?? '',
                        ));
                      }
                    },
                  );
                }).toList(),
              );
            }),
          ],
        ),
      ),
    );
  }
}
