import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UserController extends GetxController {
  final favoriteDrinks = <String>[].obs;
  final favoritePromotions = <String>[].obs;
  final cart = <Map<String, dynamic>>[].obs;

  String get uid => FirebaseAuth.instance.currentUser!.uid;

  DocumentReference get _userDoc =>
      FirebaseFirestore.instance.collection('users').doc(uid);

  @override
  void onInit() {
    super.onInit();
    listenUserData();
    _bindAutoSave(); // Bind reactive lists to automatically save changes
  }

  /// 🔥 REAL-TIME LISTENER
  void listenUserData() {
    _userDoc.snapshots().listen((doc) {
      if (!doc.exists) return;

      final data = doc.data() as Map<String, dynamic>;

      favoriteDrinks.value =
      List<String>.from(data['favoritesDrinks'] ?? []);

      favoritePromotions.value =
      List<String>.from(data['favoritesPromotions'] ?? []);

      cart.value =
      List<Map<String, dynamic>>.from(data['cart'] ?? []);
    });
  }

  /// 🔥 AUTOMATIC SAVE WHEN ANY LIST CHANGES
  void _bindAutoSave() {
    favoriteDrinks.listen((_) => saveUserData(favDrinks: favoriteDrinks.toList()));
    favoritePromotions.listen((_) => saveUserData(favPromotions: favoritePromotions.toList()));
    cart.listen((_) => saveUserData(cartItems: cart.toList()));
  }

  /// ================= FAVORITES =================
  void toggleFavoriteDrink(String title) {
    favoriteDrinks.contains(title)
        ? favoriteDrinks.remove(title)
        : favoriteDrinks.add(title);
    // No need to call saveUserData(), it updates automatically
  }

  void toggleFavoritePromotion(String title) {
    favoritePromotions.contains(title)
        ? favoritePromotions.remove(title)
        : favoritePromotions.add(title);
  }

  /// ================= CART =================
  void addToCart(Map<String, dynamic> item) {
    final index = cart.indexWhere((e) => e['title'] == item['title']);
    if (index != -1) {
      cart[index]['quantity'] = (cart[index]['quantity'] ?? 1) + 1;
      cart.refresh();
    } else {
      cart.add({...item, 'quantity': 1});
    }
  }

  void removeFromCart(String title) {
    cart.removeWhere((item) => item['title'] == title);
  }

  void increaseQty(String title) {
    final index = cart.indexWhere((item) => item['title'] == title);
    if (index != -1) {
      cart[index]['quantity'] = (cart[index]['quantity'] ?? 1) + 1;
      cart.refresh();
    }
  }

  void decreaseQty(String title) {
    final index = cart.indexWhere((item) => item['title'] == title);
    if (index != -1 && (cart[index]['quantity'] ?? 1) > 1) {
      cart[index]['quantity'] = cart[index]['quantity'] - 1;
      cart.refresh();
    }
  }
  Future<void> saveUserData({
    List<String>? favDrinks,
    List<String>? favPromotions,
    List<Map<String, dynamic>>? cartItems,
  }) async {
    await _userDoc.set({
      if (favDrinks != null) 'favoritesDrinks': favDrinks,
      if (favPromotions != null) 'favoritesPromotions': favPromotions,
      if (cartItems != null) 'cart': cartItems,
    }, SetOptions(merge: true));
  }
}
