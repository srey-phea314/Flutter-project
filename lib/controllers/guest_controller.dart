import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

class CartItem {
  final String title;
  final double price;
  final String imageUrl;
  final String sugar;
  final String preparation;
  int quantity;

  CartItem({
    required this.title,
    required this.price,
    required this.imageUrl,
    this.sugar = '50%',
    this.preparation = 'Ice Inside',
    this.quantity = 1,
  });

  Map<String, dynamic> toMap() => {
    'title': title,
    'price': price,
    'imageUrl': imageUrl,
    'sugar': sugar,
    'preparation': preparation,
    'quantity': quantity,
  };

  factory CartItem.fromMap(Map<String, dynamic> map) {
    return CartItem(
      title: map['title'] ?? '',
      price: (map['price'] ?? 0).toDouble(),
      imageUrl: map['imageUrl'] ?? '',
      sugar: map['sugar'] ?? '50%',
      preparation: map['preparation'] ?? 'Ice Inside',
      quantity: map['quantity'] ?? 1,
    );
  }
}

class GuestController extends GetxController {
  RxBool isGuest = true.obs;
  RxString username = 'Guest'.obs;
  RxString phone = ''.obs;
  RxString address = ''.obs;
  RxString photoURL = ''.obs;

  final favoriteDrinks = <String>[].obs;
  final favoritePromotions = <String>[].obs;
  final cartItems = <CartItem>[].obs;

  late String guestId;

  @override
  void onInit() {
    super.onInit();
    _initSession();
  }
  Future<void> _initSession() async {
    final prefs = await SharedPreferences.getInstance();
    guestId = prefs.getString('guestId') ?? const Uuid().v4();
    await prefs.setString('guestId', guestId);

    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await _loadUserData(user.uid);
    } else {
      await _loadGuestData();
    }
  }

  Future<void> _loadUserData(String uid) async {
    final doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
    if (!doc.exists) return;
    final data = doc.data()!;
    username.value = data['username'] ?? 'User';
    phone.value = data['phone'] ?? '';
    address.value = data['address'] ?? '';
    photoURL.value = data['photoURL'] ?? '';
    favoriteDrinks.value = List<String>.from(data['favoriteDrinks'] ?? []);
    favoritePromotions.value = List<String>.from(data['favoritePromotions'] ?? []);
    cartItems.value = (data['cart'] as List<dynamic>? ?? [])
        .map((e) => CartItem.fromMap(e as Map<String, dynamic>))
        .toList();

    isGuest.value = false;
  }

  Future<void> _loadGuestData() async {
    final doc = await FirebaseFirestore.instance.collection('guests').doc(guestId).get();
    if (!doc.exists) return;

    final data = doc.data()!;
    username.value = data['username'] ?? 'Guest';
    phone.value = data['phone'] ?? '';
    address.value = data['address'] ?? '';
    photoURL.value = data['photoURL'] ?? '';
    favoriteDrinks.value = List<String>.from(data['favoriteDrinks'] ?? []);
    favoritePromotions.value = List<String>.from(data['favoritePromotions'] ?? []);
    cartItems.value = (data['cart'] as List<dynamic>? ?? [])
        .map((e) => CartItem.fromMap(e as Map<String, dynamic>))
        .toList();

    isGuest.value = true;
  }

  Future<void> saveToFirestore() async {
    final user = FirebaseAuth.instance.currentUser;

    final data = {
      'username': username.value,
      'phone': phone.value,
      'address': address.value,
      'photoURL': photoURL.value,
      'favoriteDrinks': favoriteDrinks.toList(),
      'favoritePromotions': favoritePromotions.toList(),
      'cart': cartItems.map((e) => e.toMap()).toList(),
    };

    if (user != null) {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .set(data, SetOptions(merge: true));
    } else {
      await FirebaseFirestore.instance
          .collection('guests')
          .doc(guestId)
          .set(data, SetOptions(merge: true));
    }
  }

  // Cart functions
  Future<void> addToCart(String title, double price, String imageUrl,
      {String sugar = '50%', String preparation = 'Ice Inside', int quantity = 1}) async {
    final index = cartItems.indexWhere(
            (e) => e.title == title && e.sugar == sugar && e.preparation == preparation);
    if (index != -1) {
      cartItems[index].quantity += quantity;
    } else {
      cartItems.add(CartItem(
          title: title,
          price: price,
          imageUrl: imageUrl,
          sugar: sugar,
          preparation: preparation,
          quantity: quantity));
    }
    cartItems.refresh();
    await saveToFirestore();
  }

  Future<void> increaseQty(String title) async {
    final index = cartItems.indexWhere((e) => e.title == title);
    if (index != -1) {
      cartItems[index].quantity++;
      cartItems.refresh();
      await saveToFirestore();
    }
  }

  Future<void> decreaseQty(String title) async {
    final index = cartItems.indexWhere((e) => e.title == title);
    if (index != -1 && cartItems[index].quantity > 1) {
      cartItems[index].quantity--;
      cartItems.refresh();
      await saveToFirestore();
    }
  }

  Future<void> removeFromCart(String title) async {
    cartItems.removeWhere((e) => e.title == title);
    await saveToFirestore();
  }

  Future<void> toggleFavorite(String drinkId) async {
    if (favoriteDrinks.contains(drinkId)) {
      favoriteDrinks.remove(drinkId);
    } else {
      favoriteDrinks.add(drinkId);
    }
    //favoriteDrinks.refresh();
    await saveToFirestore();
  }

  Future<void> toggleFavoritePromotion(String promoId) async {
    if (favoritePromotions.contains(promoId)) {
      favoritePromotions.remove(promoId);
    } else {
      favoritePromotions.add(promoId);
    }
    favoritePromotions.refresh();
    await saveToFirestore();
  }

  // Reset to guest
  Future<void> resetToGuest() async {
    username.value = 'Guest';
    phone.value = '';
    address.value = '';
    photoURL.value = '';
    isGuest.value = true;
    favoriteDrinks.clear();
    favoritePromotions.clear();
    cartItems.clear();
    await saveToFirestore();
  }

  // Update controller with a specific user
  Future<void> updateUserFromFirestore(String uid) async {
    final doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
    if (!doc.exists) return;

    final data = doc.data()!;
    username.value = data['username'] ?? 'User';
    phone.value = data['phone'] ?? '';
    address.value = data['address'] ?? '';
    photoURL.value = data['photoURL'] ?? '';
    favoriteDrinks.value = List<String>.from(data['favoriteDrinks'] ?? []);
    favoritePromotions.value = List<String>.from(data['favoritePromotions'] ?? []);
    cartItems.value = (data['cart'] as List<dynamic>? ?? [])
        .map((e) => CartItem.fromMap(e as Map<String, dynamic>))
        .toList();
    isGuest.value = false;
  }
}
