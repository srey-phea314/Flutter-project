import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/Promotion.dart';

class PromotionsController extends GetxController {
  var promotions = <Promotion>[].obs;
  var favoritePromotions = <String>[].obs;

  bool isFavorite(String title) => favoritePromotions.contains(title);

  void toggleFavoriteByTitle(String title) {
    if (favoritePromotions.contains(title)) {
      favoritePromotions.remove(title);
    } else {
      favoritePromotions.add(title);
    }
  }

  @override
  void onInit() {
    super.onInit();
    fetchPromotions();
  }

  void fetchPromotions() {
    FirebaseFirestore.instance
        .collection("promotions")
        .orderBy("createdAt", descending: true)
        .snapshots()
        .listen((snapshot) {
      promotions.clear();
      promotions.addAll(
        snapshot.docs.map((doc) {
          final data = doc.data();
          return Promotion(
            id: doc.id,
            title: data['title'] ?? "",
            distance: data['distance'] ?? "",
            price: data['price']?.toString() ?? "",
            discount: data['discount']?.toString() ?? "0",
            image: data['image'],
            otherImage: data['otherImage'],
            deliveryPrice: data['deliveryprice']?.toString() ?? "",
          );
        }).toList(),
      );
    });
  }
}
